defmodule Ares.Repo.Migrations.AddCheckedInAtToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :checked_in_at, :utc_datetime
    end
  end
end
