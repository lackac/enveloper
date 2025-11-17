defmodule Enveloper.FinanceTest do
  use Enveloper.DataCase

  alias Enveloper.Finance

  describe "envelopes" do
    alias Enveloper.Finance.Envelope

    import Enveloper.AccountsFixtures, only: [user_scope_fixture: 0]
    import Enveloper.FinanceFixtures

    @invalid_attrs %{name: nil, balance: nil}

    test "list_envelopes/1 returns all scoped envelopes" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      other_envelope = envelope_fixture(other_scope)
      assert Finance.list_envelopes(scope) == [envelope]
      assert Finance.list_envelopes(other_scope) == [other_envelope]
    end

    test "get_envelope!/2 returns the envelope with given id" do
      scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      other_scope = user_scope_fixture()
      assert Finance.get_envelope!(scope, envelope.id) == envelope
      assert_raise Ecto.NoResultsError, fn -> Finance.get_envelope!(other_scope, envelope.id) end
    end

    test "create_envelope/2 with valid data creates a envelope" do
      valid_attrs = %{name: "some name", balance: 42}
      scope = user_scope_fixture()

      assert {:ok, %Envelope{} = envelope} = Finance.create_envelope(scope, valid_attrs)
      assert envelope.name == "some name"
      assert envelope.balance == 42
      assert envelope.user_id == scope.user.id
    end

    test "create_envelope/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Finance.create_envelope(scope, @invalid_attrs)
    end

    test "update_envelope/3 with valid data updates the envelope" do
      scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      update_attrs = %{name: "some updated name", balance: 43}

      assert {:ok, %Envelope{} = envelope} = Finance.update_envelope(scope, envelope, update_attrs)
      assert envelope.name == "some updated name"
      assert envelope.balance == 43
    end

    test "update_envelope/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      envelope = envelope_fixture(scope)

      assert_raise MatchError, fn ->
        Finance.update_envelope(other_scope, envelope, %{})
      end
    end

    test "update_envelope/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Finance.update_envelope(scope, envelope, @invalid_attrs)
      assert envelope == Finance.get_envelope!(scope, envelope.id)
    end

    test "delete_envelope/2 deletes the envelope" do
      scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      assert {:ok, %Envelope{}} = Finance.delete_envelope(scope, envelope)
      assert_raise Ecto.NoResultsError, fn -> Finance.get_envelope!(scope, envelope.id) end
    end

    test "delete_envelope/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      assert_raise MatchError, fn -> Finance.delete_envelope(other_scope, envelope) end
    end

    test "change_envelope/2 returns a envelope changeset" do
      scope = user_scope_fixture()
      envelope = envelope_fixture(scope)
      assert %Ecto.Changeset{} = Finance.change_envelope(scope, envelope)
    end
  end

  describe "incomes" do
    alias Enveloper.Finance.Income

    import Enveloper.AccountsFixtures, only: [user_scope_fixture: 0]
    import Enveloper.FinanceFixtures

    @invalid_attrs %{description: nil, amount: nil}

    test "list_incomes/1 returns all scoped incomes" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      income = income_fixture(scope)
      other_income = income_fixture(other_scope)
      assert Finance.list_incomes(scope) == [income]
      assert Finance.list_incomes(other_scope) == [other_income]
    end

    test "get_income!/2 returns the income with given id" do
      scope = user_scope_fixture()
      income = income_fixture(scope)
      other_scope = user_scope_fixture()
      assert Finance.get_income!(scope, income.id) == income
      assert_raise Ecto.NoResultsError, fn -> Finance.get_income!(other_scope, income.id) end
    end

    test "create_income/2 with valid data creates a income" do
      valid_attrs = %{description: "some description", amount: 42}
      scope = user_scope_fixture()

      assert {:ok, %Income{} = income} = Finance.create_income(scope, valid_attrs)
      assert income.description == "some description"
      assert income.amount == 42
      assert income.user_id == scope.user.id
    end

    test "create_income/2 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      assert {:error, %Ecto.Changeset{}} = Finance.create_income(scope, @invalid_attrs)
    end

    test "update_income/3 with valid data updates the income" do
      scope = user_scope_fixture()
      income = income_fixture(scope)
      update_attrs = %{description: "some updated description", amount: 43}

      assert {:ok, %Income{} = income} = Finance.update_income(scope, income, update_attrs)
      assert income.description == "some updated description"
      assert income.amount == 43
    end

    test "update_income/3 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      income = income_fixture(scope)

      assert_raise MatchError, fn ->
        Finance.update_income(other_scope, income, %{})
      end
    end

    test "update_income/3 with invalid data returns error changeset" do
      scope = user_scope_fixture()
      income = income_fixture(scope)
      assert {:error, %Ecto.Changeset{}} = Finance.update_income(scope, income, @invalid_attrs)
      assert income == Finance.get_income!(scope, income.id)
    end

    test "delete_income/2 deletes the income" do
      scope = user_scope_fixture()
      income = income_fixture(scope)
      assert {:ok, %Income{}} = Finance.delete_income(scope, income)
      assert_raise Ecto.NoResultsError, fn -> Finance.get_income!(scope, income.id) end
    end

    test "delete_income/2 with invalid scope raises" do
      scope = user_scope_fixture()
      other_scope = user_scope_fixture()
      income = income_fixture(scope)
      assert_raise MatchError, fn -> Finance.delete_income(other_scope, income) end
    end

    test "change_income/2 returns a income changeset" do
      scope = user_scope_fixture()
      income = income_fixture(scope)
      assert %Ecto.Changeset{} = Finance.change_income(scope, income)
    end
  end
end
