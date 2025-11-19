defmodule Enveloper.Finance.Allocation do
  use Ecto.Schema
  import Ecto.Changeset

  alias Enveloper.Finance.{Income, Envelope}

  schema "allocations" do
    field :amount, :integer
    belongs_to :income, Income
    belongs_to :envelope, Envelope
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(allocation, attrs, user_scope) do
    allocation
    |> cast(attrs, [:amount, :income_id, :envelope_id])
    |> validate_required([:amount])
    |> put_change(:user_id, user_scope.user.id)
  end
end
