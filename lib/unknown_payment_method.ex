defmodule Braintree.UnknownPaymentMethod do
  @moduledoc """
  A payment method of a type that doesn't have a dedicated struct.

  Braintree may add new types of payment methods at any time. The `type` is the name Braintree uses
  for the payment method, such as `"sepa_debit_account"`, and `details` contains everything that
  was returned for it.
  """

  use Braintree.Construction

  @type t :: %__MODULE__{
          type: String.t() | nil,
          token: String.t() | nil,
          customer_id: String.t() | nil,
          default: boolean() | nil,
          image_url: String.t() | nil,
          details: map()
        }

  defstruct type: nil,
            token: nil,
            customer_id: nil,
            default: nil,
            image_url: nil,
            details: %{}
end
