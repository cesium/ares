defmodule Ares.Repo.Migrations.AddDetailsToCompanies do
  use Ecto.Migration

  def change do
    alter table(:companies) do
      add :description, :text
      add :area, :string
      add :location, :string
      add :fair_time, :string
    end
  end
end
