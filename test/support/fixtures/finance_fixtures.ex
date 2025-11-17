defmodule Enveloper.FinanceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Enveloper.Finance` context.
  """

  @doc """
  Generate a envelope.
  """
  def envelope_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        balance: 42,
        name: "some name"
      })

    {:ok, envelope} = Enveloper.Finance.create_envelope(scope, attrs)
    envelope
  end

  @doc """
  Generate a income.
  """
  def income_fixture(scope, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        amount: 42,
        description: "some description"
      })

    {:ok, income} = Enveloper.Finance.create_income(scope, attrs)
    income
  end
end
