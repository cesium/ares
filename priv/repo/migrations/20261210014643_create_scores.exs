defmodule Ares.Repo.Migrations.CreateScores do
  use Ecto.Migration

  def change do
    create table(:scores, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :criteria, :map
      add :notes, :text
      add :judge_id, references(:users, on_delete: :nothing, type: :binary_id), null: false
      add :project_id, references(:projects, on_delete: :nothing, type: :binary_id), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:scores, [:judge_id, :project_id])
    create index(:scores, [:project_id])
  end
end
