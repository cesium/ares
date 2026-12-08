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
    test "an unpaid team is redirected to the no-access page", %{conn: conn, user: user} do
      join_team(user, %{payment_status: :none})

      assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app")
    end

    test "a paid team reaches the home", %{conn: conn, user: user} do
      join_team(user, %{payment_status: :paid})

      {:ok, _view, html} = live(conn, ~p"/app")
      assert html =~ "Welcome to the BugsByte app."
    end
  end

  describe "/app/team" do
    test "a team that still needs to pay is redirected to the no-access page", %{
      conn: conn,
      user: user
    } do
      user |> join_team(%{leader_id: user.id, payment_status: :none}) |> add_member()

      assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app/team")
    end

    test "a paid team sees its members and no code", %{conn: conn, user: user} do
      team = join_team(user, %{leader_id: user.id, payment_status: :paid})
      add_member(team)

      {:ok, _view, html} = live(conn, ~p"/app/team")
      assert html =~ "Paid"
      assert html =~ "hero-flag"
      assert html =~ "2/5"
      refute html =~ Teams.get_team!(team.id).code
    end
  end
end
