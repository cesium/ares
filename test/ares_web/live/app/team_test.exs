defmodule AresWeb.AppLive.TeamTest do
  use AresWeb.ConnCase

  import Phoenix.LiveViewTest

  alias Ares.{Accounts, AccountsFixtures, Teams, TeamsFixtures}

  setup :register_and_log_in_user

  defp join_team(user, attrs) do
    team = TeamsFixtures.team_fixture(attrs)
    {:ok, _} = Accounts.update_user_team(user, %{team_id: team.id})
    team
  end

  defp add_member(team) do
    {:ok, _} = Accounts.update_user_team(AccountsFixtures.user_fixture(), %{team_id: team.id})
  end

  describe "/app" do
    test "an unpaid team is told to pay", %{conn: conn, user: user} do
      join_team(user, %{payment_status: :none})

      {:ok, _view, html} = live(conn, ~p"/app")
      assert html =~ "still needs to pay"
    end

    test "a paid team is registered", %{conn: conn, user: user} do
      join_team(user, %{payment_status: :paid})

      {:ok, _view, html} = live(conn, ~p"/app")
      assert html =~ "is registered"
      refute html =~ "still needs to pay"
    end
  end

  describe "/app/team" do
    test "a team with one member must grow before paying", %{conn: conn, user: user} do
      join_team(user, %{leader_id: user.id, payment_status: :none})

      {:ok, _view, html} = live(conn, ~p"/app/team")
      assert html =~ "at least 2 members"
      refute html =~ ~s(href="/onboarding/payment")
    end

    test "the leader of a full team can pay", %{conn: conn, user: user} do
      user |> join_team(%{leader_id: user.id, payment_status: :none}) |> add_member()

      {:ok, _view, html} = live(conn, ~p"/app/team")
      assert html =~ ~s(href="/onboarding/payment")
    end

    test "a non-leader waits for the leader", %{conn: conn, user: user} do
      user |> join_team(%{payment_status: :none}) |> add_member()

      {:ok, _view, html} = live(conn, ~p"/app/team")
      assert html =~ "Waiting for your team leader"
      refute html =~ ~s(href="/onboarding/payment")
    end

    test "a paid team sees no payment banner or code", %{conn: conn, user: user} do
      team = join_team(user, %{leader_id: user.id, payment_status: :paid})
      add_member(team)

      {:ok, _view, html} = live(conn, ~p"/app/team")
      refute html =~ "bg-secondary/10"
      refute html =~ Teams.get_team!(team.id).code
    end
  end
end
