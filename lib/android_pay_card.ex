defmodule Braintree.AndroidPayCard do
  @moduledoc """
  AndroidPayCard structs are not created directly, but are built within
  responses from other endpoints, such as `Braintree.Customer`.

  For additional reference see:
  https://developers.braintreepayments.com/reference/response/android-pay-card/ruby
  """
  use Braintree.Construction, wrapper: "android_pay_card"

  @type t :: %__MODULE__{
          bin: String.t() | nil,
          billing_address: map() | nil,
          created_at: String.t() | nil,
          customer_id: String.t() | nil,
          default: boolean(),
          expiration_month: String.t() | nil,
          expiration_year: String.t() | nil,
          google_transaction_id: String.t() | nil,
          image_url: String.t() | nil,
          is_network_tokenized: boolean(),
          source_card_last_4: String.t() | nil,
          source_card_type: String.t() | nil,
          source_description: String.t() | nil,
          subscriptions: [map()],
          token: String.t() | nil,
          updated_at: String.t() | nil,
          virtual_card_last_4: String.t() | nil,
          virtual_card_type: String.t() | nil
        }

  defstruct bin: nil,
            billing_address: nil,
            created_at: nil,
            customer_id: nil,
            default: false,
            expiration_month: nil,
            expiration_year: nil,
            google_transaction_id: nil,
            image_url: nil,
            is_network_tokenized: false,
            source_card_last_4: nil,
            source_card_type: nil,
            source_description: nil,
            subscriptions: [],
            token: nil,
            updated_at: nil,
            virtual_card_last_4: nil,
            virtual_card_type: nil
end
