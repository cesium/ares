defmodule AresWeb.OnboardingLive.PaymentTest do
  use AresWeb.ConnCase

  import Phoenix.LiveViewTest
  import Ares.BillingFixtures

  setup :register_and_log_in_user

  test "user without a team is sent to the team page", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/app/team"}}} = live(conn, ~p"/onboarding/payment")
  end

  test "cannot view another team's payment", %{conn: conn} do
    payment = payment_fixture()

    assert {:error, {:redirect, %{to: "/app/team"}}} =
             live(conn, ~p"/onboarding/payment/#{payment.order_id}")
  end

  test "completed payment sends the team to the app home", %{conn: conn, user: user} do
    payment = payment_fixture(%{status: "completed"})
    Ares.Accounts.update_user_team(user, %{team_id: payment.team_id})

    assert {:error, {:live_redirect, %{to: "/app"}}} =
             live(conn, ~p"/onboarding/payment/#{payment.order_id}")
  end

  test "app home shows the next step for a teamless attendee", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/app")
    assert html =~ "/onboarding/team"
  end

  test "the app is for attendees only", %{conn: conn} do
    admin =
      Ares.AccountsFixtures.user_fixture()
      |> Ecto.Changeset.change(type: :admin)
      |> Ares.Repo.update!()

    assert {:error, {:redirect, %{to: "/backoffice/attendees"}}} =
             live(log_in_user(conn, admin), ~p"/app")
  end

  test "leader of a confirmed team sees the checkout total", %{conn: conn, user: user} do
    team = Ares.TeamsFixtures.team_fixture(%{leader_id: user.id, payment_status: :started})
    {:ok, _} = Ares.Accounts.update_user_team(user, %{team_id: team.id})

    {:ok, _} =
      Ares.Accounts.update_user_team(Ares.AccountsFixtures.user_fixture(), %{team_id: team.id})

    {:ok, _view, html} = live(conn, ~p"/onboarding/payment")
    assert html =~ "2× BugsByte Hackathon 2026 Ticket"
    assert html =~ "€10"
  end

  test "onboarding is for attendees only", %{conn: conn} do
    admin =
      Ares.AccountsFixtures.user_fixture()
      |> Ecto.Changeset.change(type: :admin)
      |> Ares.Repo.update!()

    assert {:error, {:redirect, %{to: "/backoffice/attendees"}}} =
             live(log_in_user(conn, admin), ~p"/onboarding/team")
  end

  test "team page invites a teamless user to onboarding", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/app/team")
    assert html =~ "/onboarding/team"
  end

  test "old links redirect, keeping subpaths and query", %{conn: conn} do
    assert redirected_to(get(conn, "/app/payment")) == "/onboarding/payment"
    assert redirected_to(get(conn, "/app/payment/ORD1")) == "/onboarding/payment/ORD1"
    assert redirected_to(get(conn, "/app/team-formation?tab=join")) == "/onboarding/team?tab=join"

    assert redirected_to(get(conn, "/app/team-formation/code?tab=join")) ==
             "/onboarding/team/code?tab=join"
  end

  test "leader with a pending payment is sent to its waiting page", %{conn: conn, user: user} do
    payment = payment_fixture(%{order_id: "PENDING1"})
    team = Ares.Teams.get_team!(payment.team_id)
    {:ok, _} = Ares.Teams.update_team(team, %{leader_id: user.id, payment_status: :started})
    {:ok, _} = Ares.Accounts.update_user_team(user, %{team_id: team.id})

    {:ok, _} =
      Ares.Accounts.update_user_team(Ares.AccountsFixtures.user_fixture(), %{team_id: team.id})

    assert {:error, {:redirect, %{to: "/onboarding/payment/PENDING1"}}} =
             live(conn, ~p"/onboarding/payment")
  end

  test "a canceled payment stops waiting and returns to the team", %{conn: conn, user: user} do
    payment = payment_fixture(%{order_id: "CANCEL1"})
    {:ok, _} = Ares.Accounts.update_user_team(user, %{team_id: payment.team_id})

    {:ok, view, _html} = live(conn, ~p"/onboarding/payment/CANCEL1")
    send(view.pid, {:payment_order_updated, %{payment | status: :canceled}})

    assert_redirect(view, "/app/team")
  end
end
