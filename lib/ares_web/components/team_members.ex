defmodule AresWeb.Components.TeamMembers do
  @moduledoc """
  A team's member list: name, email, a star on the leader and a tag on the
  current user.
  """
  use Phoenix.Component

  import AresWeb.CoreComponents, only: [icon: 1]
  import AresWeb.Helpers, only: [first_last_name: 1]

  attr :team, :map, required: true, doc: "a team with `:members` preloaded"
  attr :current_user_id, :any, default: nil

  def team_members(assigns) do
    ~H"""
    <ul class="space-y-3">
      <li :for={member <- @team.members} class="bg-surface pixel-corners p-4">
        <div class="flex flex-row justify-between items-center gap-4">
          <div class="min-w-0">
            <p class="font-semibold text-foreground text-lg flex flex-row items-center gap-2">
              {first_last_name(member.name)}
              <.icon :if={@team.leader_id == member.id} name="hero-star" />
              <span :if={@team.leader_id == member.id} class="sr-only">(leader)</span>
            </p>
            <p class="text-muted break-all">{member.email}</p>
          </div>
          <span
            :if={member.id == @current_user_id}
            class="pixel-corners bg-secondary text-secondary-content text-xl px-3 py-1 font-jersey10 uppercase"
          >
            You!
          </span>
        </div>
      </li>
    </ul>
    """
  end
end
