defmodule Braintree.TransactionLineItem do
  @moduledoc """
  Find the line items for a transaction.

  For additional reference see:
  https://developers.braintreepayments.com/reference/response/transaction-line-item/ruby
  """

  use Braintree.Construction

  alias Braintree.HTTP

  @type t :: %__MODULE__{
          commodity_code: String.t() | nil,
          description: String.t() | nil,
          discount_amount: String.t() | nil,
          kind: String.t() | nil,
          name: String.t() | nil,
          product_code: String.t() | nil,
          quantity: String.t() | nil,
          tax_amount: String.t() | nil,
          total_amount: String.t() | nil,
          unit_amount: String.t() | nil,
          unit_of_measure: String.t() | nil,
          unit_tax_amount: String.t() | nil,
          url: String.t() | nil
        }

  defstruct commodity_code: nil,
            description: nil,
            discount_amount: nil,
            kind: nil,
            name: nil,
            product_code: nil,
            quantity: nil,
            tax_amount: nil,
            total_amount: nil,
            unit_amount: nil,
            unit_of_measure: nil,
            unit_tax_amount: nil,
            url: nil

  @doc """
  Find all of the line items for a transaction using its ID.

  ## Example

      {:ok, line_items} = Braintree.TransactionLineItem.find_all("transaction_id")
  """
  @spec find_all(String.t(), Keyword.t()) :: {:ok, [t()]} | HTTP.error()
  def find_all(transaction_id, opts \\ []) do
    path = "transactions/#{transaction_id}/line_items"

    with {:ok, payload} <- HTTP.get(path, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Convert a response containing line items into a list of `TransactionLineItem` structs.

  ## Example

      [line_item] =
        Braintree.TransactionLineItem.new(%{
          "line_items" => [%{"name" => "item name", "total_amount" => "100.00"}]
        })

      line_item.name # "item name"
  """
  @spec new(%{String.t() => [map()]}) :: [t()]
  def new(%{"line_items" => line_item_maps}) do
    Enum.map(line_item_maps, &super/1)
  end
end
