defmodule AresWeb.AppLive.HomeTest do
  use AresWeb.ConnCase

  import Phoenix.LiveViewTest
  import Ares.ScheduleFixtures

  setup %{conn: conn} do
    team = Ares.TeamsFixtures.team_fixture(%{payment_status: :paid})
    user = Ares.AccountsFixtures.user_fixture()
    {:ok, _} = Ares.Accounts.update_user_team(user, %{team_id: team.id})

    {:ok, conn: log_in_user(conn, user), user: user}
  end

  test "shows placeholders without a schedule", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/app")

    assert html =~ "Hi, some name"
    assert html =~ "Not checked in"
    assert html =~ "The schedule will be announced soon."
    assert html =~ "Not submitted"
    assert element(view, "a[href='/app/schedule']", "See schedule") |> has_element?()
  end

  test "shows the check-in time after checking in", %{conn: conn, user: user} do
    {:ok, user} = Ares.Accounts.check_in_user(user)

    {:ok, _view, html} = live(conn, ~p"/app")

    assert html =~ "Checked in at"
    assert html =~ Calendar.strftime(user.checked_in_at, "%H:%M")
  end

  test "lists the next three activities", %{conn: conn} do
    yesterday = Date.add(Date.utc_today(), -1)
    tomorrow = Date.add(Date.utc_today(), 1)

    activity_fixture(%{date: yesterday, title: "Old talk"})
    activity_fixture(%{date: tomorrow, time: ~T[10:00:00], title: "Opening"})
    activity_fixture(%{date: tomorrow, time: ~T[12:00:00], title: "Lunch", type: :food})
    activity_fixture(%{date: tomorrow, time: ~T[14:00:00], title: "Talk"})
    activity_fixture(%{date: tomorrow, time: ~T[16:00:00], title: "Fourth"})

    {:ok, _view, html} = live(conn, ~p"/app")

    refute html =~ "Old talk"
    refute html =~ "Fourth"
    assert html =~ "10:00"
    assert html =~ "Opening"
    assert html =~ "Lunch"
    assert html =~ "Talk"
  end
end
