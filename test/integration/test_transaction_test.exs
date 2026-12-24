defmodule Braintree.Integration.TestTransactionTest do
  use Braintree.RecordedCase, async: true

  alias Braintree.Testing.{Nonces, TestTransaction}
  alias Braintree.Transaction

  test "settle/1 succeeds if sale has been submitted for settlement" do
    transaction = create_sale("101.00", %{options: %{submit_for_settlement: true}})

    {:ok, settle_transaction} = TestTransaction.settle(transaction.id)

    assert settle_transaction.status == "settled"
  end

  test "settle/1 fails if sale is authorized only" do
    transaction = create_sale("102.00")

    {:error, error} = TestTransaction.settle(transaction.id)

    assert error.message ==
             "Cannot transition transaction to settled, settlement_confirmed, or settlement_declined"

    refute error.params == %{}
    refute error.errors == %{}
  end

  test "settle/1 fails if transaction id is invalid" do
    assert {:error, :not_found} = TestTransaction.settle("bogus")
  end

  test "settlement_confirm/1 fails if sale is authorized only" do
    transaction = create_sale("103.00")

    {:error, error} = TestTransaction.settlement_confirm(transaction.id)

    assert error.message ==
             "Cannot transition transaction to settled, settlement_confirmed, or settlement_declined"

    refute error.params == %{}
    refute error.errors == %{}
  end

  test "settlement_confirm/1 succeeds if sale has been submitted for settlement" do
    transaction = create_sale("104.00", %{options: %{submit_for_settlement: true}})

    {:ok, settle_transaction} = TestTransaction.settlement_confirm(transaction.id)

    assert settle_transaction.status == "settlement_confirmed"
  end

  test "settlement_decline/1 fails if sale is authorized only" do
    transaction = create_sale("105.00")

    {:error, error} = TestTransaction.settlement_decline(transaction.id)

    assert error.message ==
             "Cannot transition transaction to settled, settlement_confirmed, or settlement_declined"

    refute error.params == %{}
    refute error.errors == %{}
  end

  test "settlement_decline/1 succeeds if sale has been submitted for settlement" do
    transaction = create_sale("106.00", %{options: %{submit_for_settlement: true}})

    {:ok, settle_transaction} = TestTransaction.settlement_decline(transaction.id)

    assert settle_transaction.status == "settlement_declined"
  end

  defp create_sale(amount, params \\ %{}) do
    {:ok, transaction} =
      %{amount: amount, payment_method_nonce: Nonces.transactable()}
      |> Map.merge(params)
      |> Transaction.sale()

    transaction
  end
end
