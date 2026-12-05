defmodule AresWeb.AppLive.NoAccessTest do
  use AresWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Ares.BillingFixtures
  import Ares.TeamsFixtures

  alias Ares.Accounts
  alias Ares.Accounts
  alias Ares.Billing

  describe "unpaid attendees" do
    setup :register_and_log_in_user

    test "an attendee without a team is redirected to the no-access page", %{conn: conn} do
      assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app/schedule")
    end

    test "an attendee with an unpaid team is redirected to the no-access page", %{
      conn: conn,
      user: user
    } do
      team = team_fixture()
      {:ok, _} = Accounts.update_user_team(user, %{team_id: team.id})

      assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app")
    end

    test "a payment that has started does not grant access", %{conn: conn, user: user} do
      team = team_fixture(%{payment_status: :started})
      {:ok, _} = Accounts.update_user_team(user, %{team_id: team.id})

      assert {:error, {:redirect, %{to: "/app/no-access"}}} = live(conn, ~p"/app/team")
    end

    test "renders the no-access page", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/app/no-access")

      assert html =~ "No access yet"
      assert has_element?(view, "a", "Back to the site")
    end

    test "live navigation from a public page is caught by the gate", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/faqs")

      assert {:error, {:redirect, %{to: "/app/no-access"}}} =
               live_redirect(view, to: ~p"/app/schedule")
    end
  end

  describe "paid attendees" do
    setup :register_and_log_in_user

    test "a confirmed payment grants access", %{conn: conn, user: user} do
      team = team_fixture()
      {:ok, _} = Accounts.update_user_team(user, %{team_id: team.id})
      payment_fixture(%{order_id: "order-completed", team_id: team.id})
      Billing.mark_payment_completed("order-completed")

      {:ok, view, _html} = live(conn, ~p"/app/schedule")

      assert has_element?(view, "h1", "Schedule")
    end
  end
end
