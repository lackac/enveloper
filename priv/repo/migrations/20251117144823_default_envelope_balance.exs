defmodule Enveloper.Repo.Migrations.DefaultEnvelopeBalance do
  use Ecto.Migration

  def change do
    alter table("envelopes") do
      modify :balance, :integer, default: 0
    end
  end
end
