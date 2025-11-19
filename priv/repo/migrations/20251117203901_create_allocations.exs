defmodule Enveloper.Repo.Migrations.CreateAllocations do
  use Ecto.Migration

  def change do
    create table(:allocations) do
      add :amount, :integer
      add :income_id, references(:incomes, on_delete: :nothing)
      add :envelope_id, references(:envelopes, on_delete: :nothing)
      add :user_id, references(:users, type: :id, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:allocations, [:user_id])

    create index(:allocations, [:income_id])
    create index(:allocations, [:envelope_id])
  end
end
