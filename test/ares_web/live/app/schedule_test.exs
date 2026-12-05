defmodule AresWeb.AppLive.ScheduleTest do
  use AresWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Ares.BillingFixtures
  import Ares.ScheduleFixtures
  import Ares.TeamsFixtures

  alias Ares.Accounts
  alias Ares.Billing

  describe "with a paid team" do
    setup [:register_and_log_in_user, :confirm_payment]

    test "renders the schedule page with a day panel", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/app/schedule")

      assert html =~ "Schedule"
      assert has_element?(view, "h1", "Schedule")
    end

    test "lists each day as a panel with its activities", %{conn: conn} do
      day = ~D[2026-11-19]
      activity_fixture(%{date: day, time: ~T[09:00:00], title: "Check-in"})

      {:ok, view, _html} = live(conn, ~p"/app/schedule")

      assert has_element?(view, "h3", Calendar.strftime(day, "%a %d %b"))
      assert has_element?(view, "div", "Check-in")
    end

    test "highlights the sidebar entry", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/app/schedule")

      assert has_element?(view, "#page-sidebar-desktop a[aria-current=page]", "Schedule")
    end
  end

  test "redirects anonymous visitors to the login page", %{conn: conn} do
    assert {:error, {:redirect, %{to: to}}} = live(conn, ~p"/app/schedule")
    assert to =~ "/log-in"
  end

  defp confirm_payment(%{user: user}) do
    team = team_fixture()
    {:ok, _} = Accounts.update_user_team(user, %{team_id: team.id})
    payment_fixture(%{order_id: "order-paid", team_id: team.id})
    Billing.mark_payment_completed("order-paid")

    %{}
  end
end
