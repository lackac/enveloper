defmodule Enveloper.Finance.Income do
  use Ecto.Schema
  import Ecto.Changeset

  schema "incomes" do
    field :amount, :integer
    field :description, :string
    field :user_id, :id
    has_many :allocations, Enveloper.Finance.Allocation

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(income, attrs, user_scope) do
    income
    |> cast(attrs, [:amount, :description])
    |> validate_required([:amount, :description])
    |> put_change(:user_id, user_scope.user.id)
  end
end
