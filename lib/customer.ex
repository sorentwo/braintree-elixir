defmodule Braintree.Customer do
  @moduledoc """
  You can create a customer by itself, with a payment method, or with a
  credit card with a billing address.

  For additional reference see:
  https://developers.braintreepayments.com/reference/request/customer/create/ruby
  """

  use Braintree.Construction

  alias Braintree.{
    AndroidPayCard,
    ApplePayCard,
    CreditCard,
    HTTP,
    PaypalAccount,
    Search,
    UsBankAccount
  }

  @type t :: %__MODULE__{
          id: String.t() | nil,
          company: String.t() | nil,
          email: String.t() | nil,
          fax: String.t() | nil,
          first_name: String.t() | nil,
          last_name: String.t() | nil,
          phone: String.t() | nil,
          website: String.t() | nil,
          created_at: String.t() | nil,
          updated_at: String.t() | nil,
          custom_fields: map() | String.t(),
          addresses: [map()],
          android_pay_cards: [AndroidPayCard.t()],
          apple_pay_cards: [ApplePayCard.t()],
          credit_cards: [CreditCard.t()],
          paypal_accounts: [PaypalAccount.t()],
          coinbase_accounts: [map()],
          us_bank_accounts: [UsBankAccount.t()]
        }

  defstruct id: nil,
            company: nil,
            email: nil,
            fax: nil,
            first_name: nil,
            last_name: nil,
            phone: nil,
            website: nil,
            created_at: nil,
            updated_at: nil,
            custom_fields: %{},
            addresses: [],
            android_pay_cards: [],
            apple_pay_cards: [],
            credit_cards: [],
            coinbase_accounts: [],
            paypal_accounts: [],
            us_bank_accounts: []

  @doc """
  Create a customer, or return an error response after failed validation.

  ## Example

      {:ok, customer} = Braintree.Customer.create(%{
        first_name: "Jen",
        last_name: "Smith",
        company: "Braintree",
        email: "jen@example.com",
        phone: "312.555.1234",
        fax: "614.555.5678",
        website: "www.example.com"
      })

      customer.company # "Braintree"
  """
  @spec create(map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(params \\ %{}, opts \\ []) do
    with {:ok, payload} <- HTTP.post("customers", %{customer: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Delete a customer using its ID.

  When a customer is deleted, all associated payment methods are also deleted, and all
  associated recurring billing subscriptions are canceled.

  ## Example

      :ok = Braintree.Customer.delete("customer_id")
  """
  @spec delete(String.t(), Keyword.t()) :: :ok | HTTP.error()
  def delete(id, opts \\ []) when is_binary(id) do
    with {:ok, _response} <- HTTP.delete("customers/" <> id, opts) do
      :ok
    end
  end

  @doc """
  Find a customer using its ID.

  ## Example

      {:ok, customer} = Braintree.Customer.find("customer_id")
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(id, opts \\ []) when is_binary(id) do
    with {:ok, payload} <- HTTP.get("customers/" <> id, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Update a customer using its ID along with new attributes.

  The same validations apply as when creating a customer. Any attribute not passed will
  remain unchanged.

  ## Example

      {:ok, customer} = Braintree.Customer.update("customer_id", %{
        company: "New Company Name"
      })

      customer.company # "New Company Name"
  """
  @spec update(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(id, params, opts \\ []) when is_binary(id) and is_map(params) do
    with {:ok, payload} <- HTTP.put("customers/" <> id, %{customer: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Search for customers using a map of search parameters.

  Returns `{:error, :not_found}` when nothing matches.

  ## Example

      {:ok, customers} = Braintree.Customer.search(%{first_name: %{is: "Jenna"}})
  """
  @spec search(map(), Keyword.t()) :: {:ok, [t()]} | HTTP.error()
  def search(params, opts \\ []) when is_map(params) do
    Search.perform(params, "customers", &new/1, opts)
  end

  @doc """
  Convert a map, or list of maps, into `Customer` structs.

  Nested payment methods, such as credit cards and PayPal accounts, are converted to
  structs as well.

  ## Example

      customer =
        Braintree.Customer.new(%{
          "company" => "Soren",
          "email" => "parker@example.com"
        })

      customer.company # "Soren"
  """
  @spec new([map()]) :: [t()]
  @spec new(map()) :: t()
  def new(%{"customer" => map}) do
    new(map)
  end

  def new(map) when is_map(map) do
    customer = super(map)

    %{
      customer
      | android_pay_cards: AndroidPayCard.new(customer.android_pay_cards),
        apple_pay_cards: ApplePayCard.new(customer.apple_pay_cards),
        credit_cards: CreditCard.new(customer.credit_cards),
        paypal_accounts: PaypalAccount.new(customer.paypal_accounts),
        us_bank_accounts: UsBankAccount.new(customer.us_bank_accounts)
    }
  end

  def new(list) when is_list(list) do
    Enum.map(list, &new/1)
  end
end
