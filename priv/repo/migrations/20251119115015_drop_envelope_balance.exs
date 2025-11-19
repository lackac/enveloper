defmodule Enveloper.Repo.Migrations.DropEnvelopeBalance do
  use Ecto.Migration

  def change do
    alter table("envelopes") do
      remove :balance, :integer, default: 0
    end
  end
end
