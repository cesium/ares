defmodule Ares.Repo.Seeds.Teams do
  @moduledoc """
  Paid teams with completed payments, plus one open team, built from seeded
  attendees that aren't in a team yet. Run after users.exs.
  """

  alias Ares.{Accounts, Billing, Repo, Teams}
  alias Ares.Accounts.User

  import Ecto.Query

  # {team name, member count, paid?}
  @teams [
    {"Null Pointers", 4, true},
    {"Segfault Society", 5, true},
    {"Off By One", 3, true},
    {"Merge Conflict", 2, true},
    {"Looking For Friends", 2, false}
  ]

  def run do
    if Billing.list_payments() != [] do
      Mix.shell().error("Found payments, aborting seeding teams.")
    else
      seed_teams(free_attendees())
    end
  end

  defp free_attendees do
    Repo.all(
      from u in User,
        where: u.type == :attendee and is_nil(u.team_id) and like(u.email, "attendee%"),
        order_by: u.email
    )
  end

  defp seed_teams(attendees) do
    Enum.reduce(@teams, attendees, fn {name, size, paid?}, pool ->
      if length(pool) < size do
        Mix.shell().error("Not enough free attendees for team #{name}, skipping.")
        pool
      else
        {members, rest} = Enum.split(pool, size)
        create_team(name, members, paid?)
        rest
      end
    end)
  end

  defp create_team(name, [leader | others], paid?) do
    {:ok, {:ok, team}} =
      Teams.create_and_join_team(leader, %{
        "name" => name,
        "description" => "Seeded team.",
        "experience_level" => Enum.random(~w(beginner intermediate advanced mixed)),
        "public" => !paid?
      })

    Enum.each(others, &Accounts.update_user_team(&1, %{team_id: team.id}))

    if paid? do
      {:ok, _} =
        Billing.create_payment(%{
          order_id: "seed-#{team.code}",
          amount: Billing.checkout_information(Teams.get_team!(team.id)).total,
          status: :completed,
          team_id: team.id
        })

      {:ok, _} = Teams.mark_team_as_paid(team.id)
    end

    Mix.shell().info(
      "Created team #{name} (leader #{leader.email}, #{length(others) + 1} members, #{if paid?, do: "paid", else: "open"})"
    )
  end
end

Ares.Repo.Seeds.Teams.run()
