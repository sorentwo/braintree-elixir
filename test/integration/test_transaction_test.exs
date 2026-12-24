defmodule Braintree.Integration.TestTransactionTest do
  use Braintree.RecordedCase, async: true

  alias Braintree.Testing.{Nonces, TestTransaction}
  alias Braintree.Transaction

  test "settle/1 succeeds if sale has been submitted for settlement" do
    {:ok, transaction} =
      Transaction.sale(%{
        amount: "101.00",
        payment_method_nonce: Nonces.transactable(),
        options: %{submit_for_settlement: true}
      })

    {:ok, settle_transaction} = TestTransaction.settle(transaction.id)

    assert settle_transaction.status == "settled"
  end

  test "settle/1 fails if sale is authorized only" do
    {:ok, transaction} =
      Transaction.sale(%{
        amount: "102.00",
        payment_method_nonce: Nonces.transactable()
      })

    {:error, error} = TestTransaction.settle(transaction.id)

    assert error.message ==
             "Cannot transition transaction to settled, settlement_confirmed, or settlement_declined"

    refute error.params == %{}
    refute error.errors == %{}
  end

  test "settle/1 fails if transaction id is invalid" do
    assert {:error, :not_found} = TestTransaction.settle("bogus")
  end

  test "settle_confirm/1 fails if sale is authorized only" do
    {:ok, transaction} =
      Transaction.sale(%{
        amount: "103.00",
        payment_method_nonce: Nonces.transactable()
      })

    {:error, error} = TestTransaction.settlement_confirm(transaction.id)

    assert error.message ==
             "Cannot transition transaction to settled, settlement_confirmed, or settlement_declined"

    refute error.params == %{}
    refute error.errors == %{}
  end

  test "settlement_confirm/1 succeeds if sale has been submit for settlement" do
    {:ok, transaction} =
      Transaction.sale(%{
        amount: "104.00",
        payment_method_nonce: Nonces.transactable(),
        options: %{submit_for_settlement: true}
      })

    {:ok, settle_transaction} = TestTransaction.settlement_confirm(transaction.id)

    assert settle_transaction.status == "settlement_confirmed"
  end

  test "settlement_decline/1 fails if sale is authorized only" do
    {:ok, transaction} =
      Transaction.sale(%{
        amount: "105.00",
        payment_method_nonce: Nonces.transactable()
      })

    {:error, error} = TestTransaction.settlement_decline(transaction.id)

    assert error.message ==
             "Cannot transition transaction to settled, settlement_confirmed, or settlement_declined"

    refute error.params == %{}
    refute error.errors == %{}
  end

  test "settlement_decline/1 succeeds if sale has been submit for settlement" do
    {:ok, transaction} =
      Transaction.sale(%{
        amount: "106.00",
        payment_method_nonce: Nonces.transactable(),
        options: %{submit_for_settlement: true}
      })

    {:ok, settle_transaction} = TestTransaction.settlement_decline(transaction.id)

    assert settle_transaction.status == "settlement_declined"
  end
end
