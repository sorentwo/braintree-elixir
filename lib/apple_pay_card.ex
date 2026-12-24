defmodule Braintree.ApplePayCard do
  @moduledoc """
  ApplePayCard structs are not created directly, but are built within
  responses from other endpoints, such as `Braintree.Customer`.
  """

  use Braintree.Construction, wrapper: "apple_pay_card"

  @type t :: %__MODULE__{
          billing_address: map() | nil,
          bin: String.t() | nil,
          card_type: String.t() | nil,
          cardholder_name: String.t() | nil,
          created_at: String.t() | nil,
          customer_id: String.t() | nil,
          default: boolean(),
          expiration_month: String.t() | nil,
          expiration_year: String.t() | nil,
          expired: boolean() | nil,
          image_url: String.t() | nil,
          last_4: String.t() | nil,
          payment_instrument_name: String.t() | nil,
          source_description: String.t() | nil,
          subscriptions: [map()],
          token: String.t() | nil,
          updated_at: String.t() | nil
        }

  defstruct billing_address: nil,
            bin: nil,
            card_type: nil,
            cardholder_name: nil,
            created_at: nil,
            customer_id: nil,
            default: false,
            expiration_month: nil,
            expiration_year: nil,
            expired: nil,
            image_url: nil,
            last_4: nil,
            payment_instrument_name: nil,
            source_description: nil,
            subscriptions: [],
            token: nil,
            updated_at: nil
end
