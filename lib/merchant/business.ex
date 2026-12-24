defmodule Braintree.Merchant.Business do
  @moduledoc """
  Represents the business section of a merchant account.

  For additional reference, see:
  https://developers.braintreepayments.com/reference/response/merchant-account/ruby
  """

  use Braintree.Construction

  alias Braintree.Address

  @type t :: %__MODULE__{
          address: Address.t() | map(),
          legal_name: String.t() | nil,
          dba_name: String.t() | nil,
          tax_id: String.t() | nil
        }

  defstruct address: %Address{},
            legal_name: nil,
            dba_name: nil,
            tax_id: nil
end
