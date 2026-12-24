defmodule AresWeb.OnboardingLive.PaymentTest do
  use AresWeb.ConnCase

  import Phoenix.LiveViewTest
  import Ares.BillingFixtures

  alias Ares.Billing

  setup :register_and_log_in_user

  test "user without a team is sent to the team page", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/app/team"}}} = live(conn, ~p"/onboarding/payment")
  end

  test "cannot view another team's payment", %{conn: conn} do
    payment = payment_fixture()

    assert {:error, {:redirect, %{to: "/app/team"}}} =
             live(conn, ~p"/onboarding/payment/#{payment.order_id}")
  end

  test "a completed payment shows the way to the app", %{conn: conn, user: user} do
    payment = payment_fixture(%{status: "completed"})
    Ares.Accounts.update_user_team(user, %{team_id: payment.team_id})

    {:ok, view, _html} = live(conn, ~p"/onboarding/payment/#{payment.order_id}")

    assert element(view, "a[href='/app']", "Go to the event app") |> has_element?()
  end

  test "the app redirects teamless attendees to the no-access page", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app")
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

  test "the team page redirects teamless attendees to the no-access page", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app/team")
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

  test "a pending payment shows the confirmation once it completes", %{conn: conn, user: user} do
    payment = payment_fixture(%{order_id: "COMPLETES1"})
    {:ok, _} = Ares.Accounts.update_user_team(user, %{team_id: payment.team_id})

    {:ok, view, _html} = live(conn, ~p"/onboarding/payment/COMPLETES1")

    refute view |> element("a", "Go to the event app") |> has_element?()

    {:ok, completed} = Billing.mark_payment_completed("COMPLETES1")
    send(view.pid, {:payment_order_updated, completed})

    assert view |> element("a", "Go to the event app") |> has_element?()
  end

  describe "checkout" do
    setup %{user: user} do
      team = Ares.TeamsFixtures.team_fixture(%{leader_id: user.id, payment_status: :none})
      {:ok, _} = Ares.Accounts.update_user_team(user, %{team_id: team.id})

      {:ok, _} =
        Ares.Accounts.update_user_team(Ares.AccountsFixtures.user_fixture(), %{team_id: team.id})

      %{team: team}
    end

    test "confirming the team moves it to checkout", %{conn: conn, team: team} do
      {:ok, view, _html} = live(conn, ~p"/onboarding/payment")

      assert render_click(view, "start-payment") =~ "Complete payment"
      assert Ares.Teams.get_team!(team.id).payment_status == :started
    end

    test "confirming an over-capacity team is refused", %{conn: conn, team: team} do
      {:ok, view, _html} = live(conn, ~p"/onboarding/payment")
      Ares.Event.change_attendees_limit(1)

      assert render_click(view, "start-payment") =~ "exceeds the total capacity"
      assert Ares.Teams.get_team!(team.id).payment_status == :none
    end

    test "rejects an invalid phone and NIF", %{conn: conn} do
      view = checkout(conn)

      html = render_change(view, "validate-payment", %{payment: %{mb_way_phone: "123"}})
      assert html =~ "invalid phone number"

      render_click(view, "toggle-invoice-info")

      html =
        render_change(view, "validate-payment", %{
          payment: %{mb_way_phone: "912345678", iva_number: "123456780"}
        })

      assert html =~ "invalid NIF"
      refute html =~ "invalid phone number"
    end

    test "an invalid submission stays on the form", %{conn: conn, team: team} do
      view = checkout(conn)

      assert render_submit(view, "submit-payment", %{payment: %{mb_way_phone: "123"}}) =~
               "invalid phone number"

      assert Ares.Billing.list_payments_by_team(team.id) == []
    end

    test "a missing Midas API key keeps the form filled in", %{conn: conn, team: team} do
      view = checkout(conn)

      html = render_submit(view, "submit-payment", %{payment: %{mb_way_phone: "912345678"}})

      assert html =~ "Failed to start payment"
      assert html =~ "912345678"
      assert Ares.Billing.list_payments_by_team(team.id) == []
    end
  end

  defp checkout(conn) do
    {:ok, view, _html} = live(conn, ~p"/onboarding/payment")
    render_click(view, "start-payment")
    view
  end
end
