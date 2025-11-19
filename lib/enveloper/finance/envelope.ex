defmodule Enveloper.Finance.Envelope do
  use Ecto.Schema
  import Ecto.Changeset

  schema "envelopes" do
    field :name, :string
    field :balance, :integer, virtual: true, default: 0
    field :user_id, :id
    has_many :allocations, Enveloper.Finance.Allocation
    has_many :spendings, Enveloper.Finance.Spending

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(envelope, attrs, user_scope) do
    envelope
    |> cast(attrs, [:name])
    |> validate_required([:name])
    |> put_change(:user_id, user_scope.user.id)
  end
end
