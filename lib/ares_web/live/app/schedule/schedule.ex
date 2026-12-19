defmodule AresWeb.AppLive.Schedule do
  use AresWeb, :app_view

  on_mount {AresWeb.UserAuth, :require_paid}

  alias Ares.{Event, Schedule}

  @impl true
  def mount(_params, _session, socket) do
    days = Schedule.list_days()
    activities_by_day = Map.new(days, &{&1, Schedule.list_daily_activities(&1)})

    {:ok,
     socket
     |> assign(:days, days)
     |> assign(:activities_by_day, activities_by_day)
     |> assign(:next_activity, next_activity())
     |> assign(:current_page, :schedule)}
  end

  defp next_activity do
    case Schedule.list_upcoming_activities(1, Event.local_now()) do
      [activity] -> activity
      [] -> nil
    end
  end
end
