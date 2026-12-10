defmodule Ares.Judging.Score do
  @moduledoc """
  A judge's score for a project
  """
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "scores" do
    field :criteria, :map
    field :notes, :string
    belongs_to :judge, Ares.Accounts.User
    belongs_to :project, Ares.Projects.Project

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(score, attrs) do
    score
    |> cast(attrs, [:criteria, :notes, :judge_id, :project_id])
    |> validate_required([:criteria, :judge_id, :project_id])
    |> unique_constraint([:judge_id, :project_id])
  end
end
