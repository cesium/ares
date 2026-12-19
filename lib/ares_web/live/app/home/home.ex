defmodule AresWeb.AppLive.Home do
  use AresWeb, :app_view

  on_mount {AresWeb.UserAuth, :require_paid}

  alias Ares.{Event, Schedule}

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:next, Schedule.list_upcoming_activities(3, Event.local_now()))
     |> assign(:current_page, :home)}
  end
end
