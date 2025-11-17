defmodule Enveloper.Finance do
  @moduledoc """
  The Finance context.
  """

  import Ecto.Query, warn: false
  alias Enveloper.Repo

  alias Enveloper.Finance.Envelope
  alias Enveloper.Accounts.Scope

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
end
