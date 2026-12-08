defmodule AresWeb.AppLive.Home do
  use AresWeb, :app_view

  on_mount {AresWeb.UserAuth, :require_paid}

  alias Ares.Schedule

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket) do
    {:ok,
     socket
     |> assign(:user, user)
     |> assign(:next, next_activities())
     |> assign(:current_page, :home)}
  end

  defp next_activities do
    now = NaiveDateTime.utc_now()

    Schedule.list_days()
    |> Enum.flat_map(&Schedule.list_daily_activities(&1))
    |> Enum.filter(&(NaiveDateTime.compare(NaiveDateTime.new!(&1.date, &1.time), now) != :lt))
    |> Enum.take(3)
  end
end
