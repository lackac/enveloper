defmodule Enveloper.Repo.Migrations.CreateSpendings do
  use Ecto.Migration

  def change do
    create table(:spendings) do
      add :amount, :integer
      add :envelope_id, references(:envelopes, on_delete: :nothing)
      add :user_id, references(:users, type: :id, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:spendings, [:user_id])

    create index(:spendings, [:envelope_id])
  end
end
