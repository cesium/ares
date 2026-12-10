defmodule Ares.JudgingFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Ares.Judging` context.
  """

  @doc """
  Generate a score.
  """
  def score_fixture(attrs \\ %{}) do
    {:ok, score} =
      attrs
      |> Enum.into(%{
        criteria: %{},
        notes: "some notes"
      })
      |> Map.put_new_lazy(:judge_id, fn -> Ares.AccountsFixtures.user_fixture().id end)
      |> Map.put_new_lazy(:project_id, fn -> Ares.ProjectsFixtures.project_fixture().id end)
      |> Ares.Judging.create_score()

    score
  end
end
