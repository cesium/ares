defmodule AresWeb.AppLive.Team do
  use AresWeb, :app_view

  import AresWeb.Components.{Page, TeamMembers}

  on_mount {AresWeb.UserAuth, :require_paid}

  alias Ares.Teams

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket) do
    {:ok, assign(socket, user: user, team: Teams.get_team!(user.team_id), current_page: :team)}
  end
end
