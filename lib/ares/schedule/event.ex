defmodule Ares.Schedule.Event do
  @moduledoc """
  An activity in the event schedule (Olimpíadas da Engenharia + Job Fair).
  """
  use Ecto.Schema
  import Ecto.Changeset

  @required_fields ~w(title category starts_at)a
  @optional_fields ~w(location host description ends_at)a

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "schedule_events" do
    field :title, :string
    field :category, Ecto.Enum, values: [:talk, :challenge, :break, :workshop, :fair, :other]
    field :location, :string
    field :host, :string
    field :description, :string
    field :starts_at, :utc_datetime
    field :ends_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(event, attrs) do
    event
    |> cast(attrs, @required_fields ++ @optional_fields)
    |> validate_required(@required_fields)
  end
end
