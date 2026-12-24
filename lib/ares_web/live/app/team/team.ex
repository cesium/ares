defmodule AresWeb.AppLive.Team do
  use AresWeb, :app_view

  on_mount {AresWeb.UserAuth, :require_paid}

  alias Ares.Teams

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket) do
    {:ok, assign(socket, user: user, team: Teams.get_team!(user.team_id), current_page: :team)}
  end

  defp initials(name) do
    name
    |> String.split(~r/\s+/, trim: true)
    |> Enum.map_join(&String.first/1)
    |> String.slice(0, 2)
    |> String.upcase()
  end
end
