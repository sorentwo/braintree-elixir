defmodule Braintree.Merchant.Account do
  @moduledoc """
  Manage merchant accounts in a marketplace.

  For additional reference see:
  https://developers.braintreepayments.com/reference/response/merchant-account/ruby
  """

  use Braintree.Construction

  alias Braintree.HTTP
  alias Braintree.Merchant.{Business, Funding, Individual}

  @type t :: %__MODULE__{
          individual: Individual.t() | map(),
          business: Business.t() | map(),
          funding: Funding.t() | map(),
          id: String.t() | nil,
          master_merchant_account: String.t() | nil,
          status: String.t() | nil,
          currency_iso_code: String.t() | nil,
          default: boolean()
        }

  defstruct individual: %Individual{},
            business: %Business{},
            funding: %Funding{},
            id: nil,
            master_merchant_account: nil,
            status: nil,
            currency_iso_code: nil,
            default: false

  @doc """
  Create a merchant account, or return an error response after failed validation.

  ## Example

      {:ok, merchant} = Braintree.Merchant.Account.create(%{
        individual: %{
          first_name: "Jane",
          last_name: "Doe",
          email: "jane@example.com",
          date_of_birth: "1981-11-19",
          address: %{
            street_address: "111 Main St",
            locality: "Chicago",
            region: "IL",
            postal_code: "60622"
          }
        },
        funding: %{
          destination: "bank",
          account_number: "1123581321",
          routing_number: "071101307"
        },
        tos_accepted: true,
        master_merchant_account_id: "master_merchant_id"
      })
  """
  @spec create(map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(params \\ %{}, opts \\ []) do
    with {:ok, payload} <-
           HTTP.post("merchant_accounts/create_via_api", %{merchant_account: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Update a merchant account using its ID along with new attributes.

  The same validations apply as when creating a merchant account. Any attribute not passed
  will remain unchanged.

  ## Example

      {:ok, merchant} = Braintree.Merchant.Account.update("merchant_id", %{
        funding: %{account_number: "1234567890"}
      })

      merchant.funding.account_number_last_4 # "7890"
  """
  @spec update(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(id, params, opts \\ []) when is_binary(id) do
    with {:ok, payload} <-
           HTTP.put("merchant_accounts/#{id}/update_via_api", %{merchant_account: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Find a merchant account using its ID.

  ## Example

      {:ok, merchant} = Braintree.Merchant.Account.find("merchant_id")
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(id, opts \\ []) when is_binary(id) do
    with {:ok, payload} <- HTTP.get("merchant_accounts/" <> id, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Convert a response containing a merchant account into an `Account` struct.

  ## Example

      merchant = Braintree.Merchant.Account.new(%{"merchant_account" => %{"status" => "active"}})

      merchant.status # "active"
  """
  @spec new(map()) :: t()
  def new(%{"merchant_account" => map}), do: super(map)
end
