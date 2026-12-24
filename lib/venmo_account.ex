defmodule Braintree.VenmoAccount do
  @moduledoc """
  VenmoAccount structs are not created directly, but are built within
  responses from other endpoints, such as `Braintree.Customer`.
  """

  use Braintree.Construction, wrapper: "venmo_account"

  @type t :: %__MODULE__{
          created_at: String.t() | nil,
          customer_global_id: String.t() | nil,
          customer_id: String.t() | nil,
          default: boolean() | nil,
          global_id: String.t() | nil,
          image_url: String.t() | nil,
          source_description: String.t() | nil,
          token: String.t() | nil,
          updated_at: String.t() | nil,
          username: String.t() | nil,
          venmo_user_id: String.t() | nil
        }

  defstruct customer_global_id: nil,
            created_at: nil,
            customer_id: nil,
            default: nil,
            global_id: nil,
            image_url: nil,
            source_description: nil,
            token: nil,
            updated_at: nil,
            username: nil,
            venmo_user_id: nil
end
