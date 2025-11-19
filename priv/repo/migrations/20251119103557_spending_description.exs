defmodule Enveloper.Repo.Migrations.SpendingDescription do
  use Ecto.Migration

  def change do
    alter table("spendings") do
      add :description, :string
    end
  end
end
