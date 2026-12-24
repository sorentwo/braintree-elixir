defmodule Braintree.PaypalAccount do
  @moduledoc """
  Find, update and delete PayPal accounts using a payment method token.
  """

  use Braintree.Construction, wrapper: "paypal_account"

  alias Braintree.HTTP

  @type t :: %__MODULE__{
          billing_agreement_id: String.t() | nil,
          created_at: String.t() | nil,
          customer_id: String.t() | nil,
          email: String.t() | nil,
          image_url: String.t() | nil,
          payer_info: map() | nil,
          token: String.t() | nil,
          updated_at: String.t() | nil,
          default: boolean(),
          is_channel_initiated: boolean(),
          subscriptions: [map()]
        }

  defstruct billing_agreement_id: nil,
            created_at: nil,
            customer_id: nil,
            default: false,
            email: nil,
            image_url: nil,
            is_channel_initiated: false,
            payer_info: nil,
            subscriptions: [],
            token: nil,
            updated_at: nil

  @doc """
  Find a PayPal account using its token, or return an error if the token is invalid.

  ## Example

      {:ok, paypal_account} = Braintree.PaypalAccount.find("token")
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(token, opts \\ []) do
    path = "payment_methods/paypal_account/" <> token

    with {:ok, %{"paypal_account" => map}} <- HTTP.get(path, opts) do
      {:ok, new(map)}
    end
  end

  @doc """
  Update a PayPal account using its token, or return an error if the token is invalid.

  ## Example

      {:ok, paypal_account} = Braintree.PaypalAccount.update("token", %{
        options: %{make_default: true}
      })

      paypal_account.default # true
  """
  @spec update(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(token, params, opts \\ []) do
    path = "payment_methods/paypal_account/" <> token

    with {:ok, %{"paypal_account" => map}} <- HTTP.put(path, %{paypal_account: params}, opts) do
      {:ok, new(map)}
    end
  end

  @doc """
  Delete a PayPal account using its token, or return an error if the token is invalid.

  ## Example

      :ok = Braintree.PaypalAccount.delete("token")
  """
  @spec delete(String.t(), Keyword.t()) :: :ok | HTTP.error()
  def delete(token, opts \\ []) do
    path = "payment_methods/paypal_account/" <> token

    with {:ok, _payload} <- HTTP.delete(path, opts) do
      :ok
    end
  end
end
