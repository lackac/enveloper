defmodule Enveloper.Finance.Spending do
  use Ecto.Schema
  import Ecto.Changeset

  schema "spendings" do
    field :amount, :integer
    field :description, :string
    belongs_to :envelope, Enveloper.Finance.Envelope
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(spending, attrs, user_scope) do
    spending
    |> cast(attrs, [:amount, :description, :envelope_id])
    |> validate_required([:amount])
    |> put_change(:user_id, user_scope.user.id)
  end
end
