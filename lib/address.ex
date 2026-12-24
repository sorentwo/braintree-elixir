defmodule Braintree.Address do
  @moduledoc """
  Manage the addresses that belong to a customer.

  The address struct is also used within merchant accounts.

  For additional reference see:
  https://developers.braintreepayments.com/reference/request/address/create/ruby
  """

  use Braintree.Construction, wrapper: "address"

  alias Braintree.HTTP

  @type t :: %__MODULE__{
          id: String.t() | nil,
          company: String.t() | nil,
          created_at: String.t() | nil,
          updated_at: String.t() | nil,
          first_name: String.t() | nil,
          last_name: String.t() | nil,
          locality: String.t() | nil,
          postal_code: String.t() | nil,
          region: String.t() | nil,
          street_address: String.t() | nil,
          country_code_alpha2: String.t() | nil,
          country_code_alpha3: String.t() | nil,
          country_code_numeric: String.t() | nil,
          country_name: String.t() | nil,
          customer_id: String.t() | nil,
          extended_address: String.t() | nil
        }

  defstruct id: nil,
            company: nil,
            created_at: nil,
            updated_at: nil,
            first_name: nil,
            last_name: nil,
            locality: nil,
            postal_code: nil,
            region: nil,
            street_address: nil,
            country_code_alpha2: nil,
            country_code_alpha3: nil,
            country_code_numeric: nil,
            country_name: nil,
            customer_id: nil,
            extended_address: nil

  @doc """
  Create an address for a customer, or return an error response after failed validation.

  ## Example

      {:ok, address} = Braintree.Address.create("customer_id", %{
        first_name: "Jenna",
        company: "Braintree"
      })

      address.company # "Braintree"
  """
  @spec create(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(customer_id, params \\ %{}, opts \\ []) when is_binary(customer_id) do
    with {:ok, payload} <-
           HTTP.post("customers/#{customer_id}/addresses/", %{address: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Delete an address using its customer ID and address ID.

  ## Example

      :ok = Braintree.Address.delete("customer_id", "address_id")
  """
  @spec delete(String.t(), String.t(), Keyword.t()) :: :ok | HTTP.error()
  def delete(customer_id, id, opts \\ []) when is_binary(customer_id) and is_binary(id) do
    with {:ok, _reponse} <- HTTP.delete("customers/#{customer_id}/addresses/" <> id, opts) do
      :ok
    end
  end

  @doc """
  Update an address using its customer ID and address ID, along with new attributes.

  The same validations apply as when creating an address. Any attribute not passed will
  remain unchanged.

  ## Example

      {:ok, address} = Braintree.Address.update("customer_id", "address_id", %{
        company: "New Company Name"
      })

      address.company # "New Company Name"
  """
  @spec update(String.t(), String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(customer_id, id, params, opts \\ []) when is_binary(customer_id) and is_binary(id) do
    with {:ok, payload} <-
           HTTP.put("customers/#{customer_id}/addresses/" <> id, %{address: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Find an address using its customer ID and address ID.

  ## Example

      {:ok, address} = Braintree.Address.find("customer_id", "address_id")
  """
  @spec find(String.t(), String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(customer_id, id, opts \\ []) when is_binary(customer_id) and is_binary(id) do
    with {:ok, payload} <- HTTP.get("customers/#{customer_id}/addresses/" <> id, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Convert a map, or list of maps, into `Address` structs.

  ## Example

      address = Braintree.Address.new(%{"company" => "Braintree"})

      address.company # "Braintree"
  """
  @spec new([map()]) :: [t()]
  @spec new(map()) :: t()
  def new(params), do: super(params)
end
