defmodule AresWeb.AppLive.Schedule do
  use AresWeb, :app_view

  on_mount {AresWeb.UserAuth, :require_paid}

  alias Ares.Schedule

  @impl true
  def mount(_params, _session, socket) do
    days = Schedule.list_days()
    activities_by_day = Map.new(days, &{&1, Schedule.list_daily_activities(&1)})
    next_activity = find_next_activity(days, activities_by_day)

    {:ok,
     socket
     |> assign(:days, days)
     |> assign(:activities_by_day, activities_by_day)
     |> assign(:next_activity, next_activity)
     |> assign(:current_page, :schedule)}
  end

  defp find_next_activity(days, activities_by_day) do
    now = NaiveDateTime.utc_now()

    days
    |> Enum.flat_map(&Map.fetch!(activities_by_day, &1))
    |> Enum.find(fn activity ->
      NaiveDateTime.compare(NaiveDateTime.new!(activity.date, activity.time), now) != :lt
    end)
  end
end
