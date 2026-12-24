defmodule Braintree.UsBankAccount do
  @moduledoc """
  UsBankAccount structs are not created directly, but are built within
  responses from other endpoints, such as `Braintree.Customer`.
  """

  use Braintree.Construction, wrapper: "us_bank_account"

  @type t :: %__MODULE__{
          account_number: String.t() | nil,
          account_type: String.t() | nil,
          ach_mandate: map() | nil,
          bank_name: String.t() | nil,
          business_name: String.t() | nil,
          customer_id: String.t() | nil,
          customer_global_id: String.t() | nil,
          account_holder_name: String.t() | nil,
          default: boolean() | nil,
          first_name: String.t() | nil,
          global_id: String.t() | nil,
          image_url: String.t() | nil,
          last_4: String.t() | nil,
          last_name: String.t() | nil,
          ownership_type: String.t() | nil,
          routing_number: String.t() | nil,
          token: String.t() | nil,
          vaulted_in_blue: String.t() | nil,
          verifications: [map()],
          verified: boolean() | nil,
          verified_by: String.t() | nil,
          created_at: String.t() | nil,
          updated_at: String.t() | nil
        }

  defstruct account_number: nil,
            account_type: nil,
            ach_mandate: nil,
            bank_name: nil,
            business_name: nil,
            customer_id: nil,
            customer_global_id: nil,
            account_holder_name: nil,
            default: nil,
            first_name: nil,
            global_id: nil,
            image_url: nil,
            last_4: nil,
            last_name: nil,
            ownership_type: nil,
            routing_number: nil,
            token: nil,
            vaulted_in_blue: nil,
            verifications: [],
            verified: nil,
            verified_by: nil,
            created_at: nil,
            updated_at: nil
end
