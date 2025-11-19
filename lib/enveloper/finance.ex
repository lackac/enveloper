defmodule Enveloper.Finance do
  @moduledoc """
  The Finance context.
  """

  import Ecto.Query, warn: false
  alias Enveloper.Repo

  alias Enveloper.Accounts.Scope
  alias Enveloper.Finance.{Envelope, Allocation, Spending}

  @doc """
  Subscribes to scoped notifications about any envelope changes.

  The broadcasted messages match the pattern:

    * {:created, %Envelope{}}
    * {:updated, %Envelope{}}
    * {:deleted, %Envelope{}}

  """
  def subscribe_envelopes(%Scope{} = scope) do
    key = scope.user.id

    Phoenix.PubSub.subscribe(Enveloper.PubSub, "user:#{key}:envelopes")
  end

  defp broadcast_envelope(%Scope{} = scope, message) do
    key = scope.user.id

    Phoenix.PubSub.broadcast(Enveloper.PubSub, "user:#{key}:envelopes", message)
  end

  @doc """
  Returns the list of envelopes.

  ## Examples

      iex> list_envelopes(scope)
      [%Envelope{}, ...]

  """
  def list_envelopes(%Scope{} = scope) do
    Repo.all_by(Envelope, user_id: scope.user.id)
  end

  def list_envelopes_with_balance(%Scope{} = scope) do
    allocations =
      from a in Allocation,
        where: a.envelope_id == parent_as(:envelope).id,
        select: coalesce(sum(a.amount), 0)

    spendings =
      from s in Spending,
        where: s.envelope_id == parent_as(:envelope).id,
        select: coalesce(sum(s.amount), 0)

    Repo.all(
      from e in Envelope,
        as: :envelope,
        where: e.user_id == ^scope.user.id,
        select: %{
          e
          | balance: subquery(allocations) - subquery(spendings)
        }
    )
  end

  @doc """
  Gets a single envelope.

  Raises `Ecto.NoResultsError` if the Envelope does not exist.

  ## Examples

      iex> get_envelope!(scope, 123)
      %Envelope{}

      iex> get_envelope!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_envelope!(%Scope{} = scope, id) do
    Repo.get_by!(Envelope, id: id, user_id: scope.user.id)
  end

  @doc """
  Creates a envelope.

  ## Examples

      iex> create_envelope(scope, %{field: value})
      {:ok, %Envelope{}}

      iex> create_envelope(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_envelope(%Scope{} = scope, attrs) do
    with {:ok, envelope = %Envelope{}} <-
           %Envelope{}
           |> Envelope.changeset(attrs, scope)
           |> Repo.insert() do
      broadcast_envelope(scope, {:created, envelope})
      {:ok, envelope}
    end
  end

  @doc """
  Updates a envelope.

  ## Examples

      iex> update_envelope(scope, envelope, %{field: new_value})
      {:ok, %Envelope{}}

      iex> update_envelope(scope, envelope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_envelope(%Scope{} = scope, %Envelope{} = envelope, attrs) do
    true = envelope.user_id == scope.user.id

    with {:ok, envelope = %Envelope{}} <-
           envelope
           |> Envelope.changeset(attrs, scope)
           |> Repo.update() do
      broadcast_envelope(scope, {:updated, envelope})
      {:ok, envelope}
    end
  end

  @doc """
  Deletes a envelope.

  ## Examples

      iex> delete_envelope(scope, envelope)
      {:ok, %Envelope{}}

      iex> delete_envelope(scope, envelope)
      {:error, %Ecto.Changeset{}}

  """
  def delete_envelope(%Scope{} = scope, %Envelope{} = envelope) do
    true = envelope.user_id == scope.user.id

    with {:ok, envelope = %Envelope{}} <-
           Repo.delete(envelope) do
      broadcast_envelope(scope, {:deleted, envelope})
      {:ok, envelope}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking envelope changes.

  ## Examples

      iex> change_envelope(scope, envelope)
      %Ecto.Changeset{data: %Envelope{}}

  """
  def change_envelope(%Scope{} = scope, %Envelope{} = envelope, attrs \\ %{}) do
    true = envelope.user_id == scope.user.id

    Envelope.changeset(envelope, attrs, scope)
  end

  alias Enveloper.Finance.Income
  alias Enveloper.Accounts.Scope

  @doc """
  Subscribes to scoped notifications about any income changes.

  The broadcasted messages match the pattern:

    * {:created, %Income{}}
    * {:updated, %Income{}}
    * {:deleted, %Income{}}

  """
  def subscribe_incomes(%Scope{} = scope) do
    key = scope.user.id

    Phoenix.PubSub.subscribe(Enveloper.PubSub, "user:#{key}:incomes")
  end

  defp broadcast_income(%Scope{} = scope, message) do
    key = scope.user.id

    Phoenix.PubSub.broadcast(Enveloper.PubSub, "user:#{key}:incomes", message)
  end

  @doc """
  Returns the list of incomes.

  ## Examples

      iex> list_incomes(scope)
      [%Income{}, ...]

  """
  def list_incomes(%Scope{} = scope) do
    Repo.all_by(Income, user_id: scope.user.id)
  end

  @doc """
  Gets a single income.

  Raises `Ecto.NoResultsError` if the Income does not exist.

  ## Examples

      iex> get_income!(scope, 123)
      %Income{}

      iex> get_income!(scope, 456)
      ** (Ecto.NoResultsError)

  """
  def get_income!(%Scope{} = scope, id) do
    Repo.get_by!(Income, id: id, user_id: scope.user.id)
  end

  @doc """
  Creates a income.

  ## Examples

      iex> create_income(scope, %{field: value})
      {:ok, %Income{}}

      iex> create_income(scope, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_income(%Scope{} = scope, attrs) do
    with {:ok, income = %Income{}} <-
           %Income{}
           |> Income.changeset(attrs, scope)
           |> Repo.insert() do
      broadcast_income(scope, {:created, income})
      {:ok, income}
    end
  end

  @doc """
  Updates a income.

  ## Examples

      iex> update_income(scope, income, %{field: new_value})
      {:ok, %Income{}}

      iex> update_income(scope, income, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_income(%Scope{} = scope, %Income{} = income, attrs) do
    true = income.user_id == scope.user.id

    with {:ok, income = %Income{}} <-
           income
           |> Income.changeset(attrs, scope)
           |> Repo.update() do
      broadcast_income(scope, {:updated, income})
      {:ok, income}
    end
  end

  @doc """
  Deletes a income.

  ## Examples

      iex> delete_income(scope, income)
      {:ok, %Income{}}

      iex> delete_income(scope, income)
      {:error, %Ecto.Changeset{}}

  """
  def delete_income(%Scope{} = scope, %Income{} = income) do
    true = income.user_id == scope.user.id

    with {:ok, income = %Income{}} <-
           Repo.delete(income) do
      broadcast_income(scope, {:deleted, income})
      {:ok, income}
    end
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking income changes.

  ## Examples

      iex> change_income(scope, income)
      %Ecto.Changeset{data: %Income{}}

  """
  def change_income(%Scope{} = scope, %Income{} = income, attrs \\ %{}) do
    true = income.user_id == scope.user.id

    Income.changeset(income, attrs, scope)
  end

  def list_allocations_for_income(%Scope{} = scope, income_id) do
    Repo.all(
      from a in Allocation,
        where: a.income_id == ^income_id and a.user_id == ^scope.user.id,
        preload: [:envelope]
    )
  end

  def available_income_amount(%Scope{} = scope, %Income{} = income) do
    allocated =
      Repo.one(
        from a in Allocation,
          where: a.income_id == ^income.id and a.user_id == ^scope.user.id,
          select: sum(a.amount)
      ) || 0

    income.amount - allocated
  end

  def calculate_envelope_balance(%Scope{} = scope, envelope_id) do
    allocated =
      Repo.one(
        from a in Allocation,
          where: a.envelope_id == ^envelope_id and a.user_id == ^scope.user.id,
          select: sum(a.amount)
      ) || 0

    spent =
      Repo.one(
        from s in Spending,
          where: s.envelope_id == ^envelope_id and s.user_id == ^scope.user.id,
          select: sum(s.amount)
      ) || 0

    allocated - spent
  end

  def create_allocation(%Scope{} = scope, attrs) do
    %Allocation{}
    |> Allocation.changeset(attrs, scope)
    |> Repo.insert()
  end

  def list_spendings_for_envelope(%Scope{} = scope, envelope_id) do
    Repo.all(
      from s in Spending,
        where: s.envelope_id == ^envelope_id and s.user_id == ^scope.user.id,
        order_by: [desc: s.inserted_at]
    )
  end

  def create_spending(%Scope{} = scope, attrs) do
    %Spending{}
    |> Spending.changeset(attrs, scope)
    |> Repo.insert()
  end
end
