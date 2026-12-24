defmodule Braintree.CreditCardVerification do
  @moduledoc """
  Search for credit card verifications.

  For additional reference see:
  https://developers.braintreepayments.com/reference/response/credit-card-verification/ruby
  """

  use Braintree.Construction

  alias Braintree.{Address, CreditCard, HTTP, Search}

  @type t :: %__MODULE__{
          amount: String.t() | nil,
          avs_error_response_code: String.t() | nil,
          avs_postal_code_response_code: String.t() | nil,
          avs_street_address_response_code: String.t() | nil,
          billing: Address.t() | map(),
          created_at: String.t() | nil,
          credit_card: CreditCard.t() | map(),
          currency_iso_code: String.t() | nil,
          cvv_response_code: String.t() | nil,
          gateway_rejection_reason: String.t() | nil,
          id: String.t() | nil,
          merchant_account_id: String.t() | nil,
          processor_response_code: String.t() | nil,
          processor_response_text: String.t() | nil,
          risk_data: map(),
          status: String.t() | nil
        }

  defstruct amount: nil,
            avs_error_response_code: nil,
            avs_postal_code_response_code: nil,
            avs_street_address_response_code: nil,
            billing: %Address{},
            created_at: nil,
            credit_card: %CreditCard{},
            currency_iso_code: nil,
            cvv_response_code: nil,
            gateway_rejection_reason: nil,
            id: nil,
            merchant_account_id: nil,
            processor_response_code: nil,
            processor_response_text: nil,
            risk_data: %{},
            status: nil

  @doc """
  Search for credit card verifications using a map of search parameters.

  Returns `{:error, :not_found}` when nothing matches.

  ## Example

      search_params = %{
        amount: %{min: "10.0", max: "15.0"},
        status: ["approved", "pending"]
      }

      {:ok, verifications} = Braintree.CreditCardVerification.search(search_params)
  """
  @spec search(map(), Keyword.t()) :: {:ok, [t()]} | HTTP.error()
  def search(params, opts \\ []) when is_map(params) do
    Search.perform(params, "verifications", &new/1, opts)
  end

  @doc """
  Convert a map, or list of maps, into `CreditCardVerification` structs.

  ## Example

      verification = Braintree.CreditCardVerification.new(%{"status" => "verified"})

      verification.status # "verified"
  """
  @spec new([map()]) :: [t()]
  @spec new(map()) :: t()
  def new(%{"credit_card_verification" => map}) do
    new(map)
  end

  def new(map) when is_map(map) do
    super(map)
  end

  def new(list) when is_list(list) do
    Enum.map(list, &new/1)
  end
end
