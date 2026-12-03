defmodule AresWeb.AppLive.Team do
  use AresWeb, :app_view

  import AresWeb.Components.{Page, PaymentBadge, TeamMembers}

  alias Ares.Teams

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket) do
    team = user.team_id && Teams.get_team!(user.team_id)

    {:ok, assign(socket, user: user, team: team, current_page: :team)}
  end
end
