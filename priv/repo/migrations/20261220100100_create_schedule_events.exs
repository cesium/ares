defmodule Ares.Repo.Migrations.CreateScheduleEvents do
  use Ecto.Migration

  def change do
    create table(:schedule_events, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :title, :string, null: false
      add :category, :string, null: false
      add :location, :string
      add :host, :string
      add :description, :text
      add :starts_at, :utc_datetime, null: false
      add :ends_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create index(:schedule_events, [:starts_at])
  end
end
