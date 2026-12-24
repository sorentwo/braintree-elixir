defmodule Braintree.Testing.TestTransaction do
  @moduledoc """
  Transition sandbox transactions between states, for testing purposes only.

  Transactions can be moved to the settled, settlement_confirmed, or settlement_declined
  states without waiting for them to settle.
  """

  alias Braintree.HTTP
  alias Braintree.Transaction

  @doc """
  Transition a transaction to the `settled` status.

  This allows for testing of refunds.

  ## Example

      {:ok, transaction} = Braintree.Testing.TestTransaction.settle("transaction_id")

      transaction.status # "settled"
  """
  @spec settle(String.t()) :: {:ok, Transaction.t()} | HTTP.error()
  def settle(transaction_id) do
    path = "transactions/#{transaction_id}/settle"

    with {:ok, payload} <- HTTP.put(path), do: response(payload)
  end

  @doc """
  Transition a transaction to the `settlement_confirmed` status.

  ## Example

      {:ok, transaction} = Braintree.Testing.TestTransaction.settlement_confirm("transaction_id")

      transaction.status # "settlement_confirmed"
  """
  @spec settlement_confirm(String.t()) :: {:ok, Transaction.t()} | HTTP.error()
  def settlement_confirm(transaction_id) do
    path = "transactions/#{transaction_id}/settlement_confirm"

    with {:ok, payload} <- HTTP.put(path), do: response(payload)
  end

  @doc """
  Transition a transaction to the `settlement_declined` status.

  ## Example

      {:ok, transaction} = Braintree.Testing.TestTransaction.settlement_decline("transaction_id")

      transaction.status # "settlement_declined"
  """
  @spec settlement_decline(String.t()) :: {:ok, Transaction.t()} | HTTP.error()
  def settlement_decline(transaction_id) do
    path = "transactions/#{transaction_id}/settlement_decline"

    with {:ok, payload} <- HTTP.put(path), do: response(payload)
  end

  defp response(%{"transaction" => map}) do
    {:ok, Transaction.new(map)}
  end
end
