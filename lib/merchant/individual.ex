defmodule Braintree.Merchant.Individual do
  @moduledoc """
  Represents the individual section of a merchant account.

  For additional reference, see:
  https://developers.braintreepayments.com/reference/response/merchant-account/ruby
  """

  use Braintree.Construction

  alias Braintree.Address

  @type t :: %__MODULE__{
          address: Address.t() | map(),
          first_name: String.t() | nil,
          last_name: String.t() | nil,
          email: String.t() | nil,
          phone: String.t() | nil,
          date_of_birth: String.t() | nil,
          ssn_last_4: String.t() | nil
        }

  defstruct address: %Address{},
            first_name: nil,
            last_name: nil,
            email: nil,
            phone: nil,
            date_of_birth: nil,
            ssn_last_4: nil
end
