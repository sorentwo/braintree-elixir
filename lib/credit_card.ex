defmodule Braintree.CreditCard do
  @moduledoc """
  CreditCard structs are not created directly, but are built within
  responses from other endpoints, such as `Braintree.Customer`.
  """

  use Braintree.Construction, wrapper: "credit_card"

  @type t :: %__MODULE__{
          bin: String.t() | nil,
          billing_address: map() | nil,
          card_type: String.t() | nil,
          cardholder_name: String.t() | nil,
          commercial: String.t(),
          country_of_issuance: String.t(),
          customer_id: String.t() | nil,
          customer_location: String.t() | nil,
          debit: String.t(),
          default: boolean(),
          durbin_regulated: String.t(),
          expiration_month: String.t() | nil,
          expiration_year: String.t() | nil,
          expired: boolean() | nil,
          healthcare: String.t(),
          image_url: String.t() | nil,
          issuing_bank: String.t(),
          last_4: String.t() | nil,
          payroll: String.t(),
          prepaid: String.t(),
          token: String.t() | nil,
          unique_number_identifier: String.t() | nil,
          created_at: String.t() | nil,
          updated_at: String.t() | nil,
          venmo_sdk: boolean() | String.t(),
          subscriptions: [map()],
          verifications: [map()]
        }

  defstruct bin: nil,
            billing_address: nil,
            card_type: nil,
            cardholder_name: nil,
            commercial: "Unknown",
            country_of_issuance: "Unknown",
            customer_id: nil,
            customer_location: nil,
            debit: "Unknown",
            default: false,
            durbin_regulated: "Unknown",
            expiration_month: nil,
            expiration_year: nil,
            expired: nil,
            healthcare: "Unknown",
            image_url: nil,
            issuing_bank: "Unknown",
            last_4: nil,
            payroll: "Unknown",
            prepaid: "Unknown",
            token: nil,
            unique_number_identifier: nil,
            created_at: nil,
            updated_at: nil,
            venmo_sdk: "Unknown",
            subscriptions: [],
            verifications: []
end
