defmodule Braintree.Discount do
  @moduledoc """
  Add-ons and discounts are created in the Control Panel. You cannot create or update them through the API.

  Add-ons and discounts can be applied manually on a case-by-case
  basis, or you can associate them with certain plans to apply them
  automatically to new subscriptions. When creating a subscription,
  it will automatically inherit any add-ons and/or discounts
  associated with the plan. You can override those details at the
  time you create or update the subscription.
  """

  use Braintree.Construction

  alias Braintree.HTTP

  @type t :: %__MODULE__{
          id: String.t() | nil,
          amount: String.t() | nil,
          current_billing_cycle: non_neg_integer() | nil,
          description: String.t() | nil,
          kind: String.t() | nil,
          name: String.t() | nil,
          never_expires?: boolean(),
          number_of_billing_cycles: non_neg_integer() | nil,
          quantity: non_neg_integer() | nil
        }

  defstruct id: nil,
            amount: nil,
            current_billing_cycle: nil,
            description: nil,
            kind: nil,
            name: nil,
            never_expires?: false,
            number_of_billing_cycles: 0,
            quantity: nil

  @doc """
  Returns a collection of Braintree::Discount objects.

  ## Example

      {:ok, discounts} = Braintree.Discount.all()
  """
  @spec all(Keyword.t()) :: {:ok, [t()]} | HTTP.error()
  def all(opts \\ []) do
    with {:ok, payload} <- HTTP.get("discounts", opts) do
      %{"discounts" => discounts} = payload

      {:ok, new(discounts)}
    end
  end
end
