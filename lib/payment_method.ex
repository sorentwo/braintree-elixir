defmodule Braintree.PaymentMethod do
  @moduledoc """
  Create, update, find and delete payment methods.

  Functions return a struct for the type of payment method, such as `Braintree.CreditCard` or
  `Braintree.PaypalAccount`. See `t:t/0` for all of the possible types. Types without a dedicated
  struct are returned as a `Braintree.UnknownPaymentMethod`.
  """

  alias Braintree.{
    AndroidPayCard,
    ApplePayCard,
    CreditCard,
    HTTP,
    PaypalAccount,
    UnknownPaymentMethod,
    UsBankAccount,
    VenmoAccount
  }

  @type t ::
          AndroidPayCard.t()
          | ApplePayCard.t()
          | CreditCard.t()
          | PaypalAccount.t()
          | UnknownPaymentMethod.t()
          | UsBankAccount.t()
          | VenmoAccount.t()

  @doc """
  Create a payment method, or return an error response after failed validation.

  ## Example

      {:ok, customer} = Braintree.Customer.create(%{
        first_name: "Jen",
        last_name: "Smith"
      })

      {:ok, credit_card} = Braintree.PaymentMethod.create(%{
        customer_id: customer.id,
        payment_method_nonce: Braintree.Testing.Nonces.transactable()
      })

      credit_card.card_type # "Visa"
  """
  @spec create(map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(params \\ %{}, opts \\ []) do
    with {:ok, payload} <- HTTP.post("payment_methods", %{payment_method: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Update a payment method using its token, or return an error response after failed validation.

  ## Example

      {:ok, customer} = Braintree.Customer.create(%{
        first_name: "Jen",
        last_name: "Smith"
      })

      {:ok, credit_card} = Braintree.PaymentMethod.create(%{
        customer_id: customer.id,
        cardholder_name: "CH Name",
        payment_method_nonce: Braintree.Testing.Nonces.transactable()
      })

      {:ok, payment_method} = Braintree.PaymentMethod.update(
        credit_card.token,
        %{cardholder_name: "NEW"}
      )

      payment_method.cardholder_name # "NEW"
  """
  @spec update(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(token, params \\ %{}, opts \\ []) do
    path = "payment_methods/any/" <> token

    with {:ok, payload} <- HTTP.put(path, %{payment_method: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Delete a payment method using its token, or return an error if the token is invalid.

  ## Example

      :ok = Braintree.PaymentMethod.delete("token")
  """
  @spec delete(String.t(), Keyword.t()) :: :ok | HTTP.error()
  def delete(token, opts \\ []) do
    path = "payment_methods/any/" <> token

    with {:ok, _response} <- HTTP.delete(path, opts) do
      :ok
    end
  end

  @doc """
  Find a payment method using its token, or return an error if the token is invalid.

  ## Example

      {:ok, payment_method} = Braintree.PaymentMethod.find("token")

      payment_method.card_type # "Visa"
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(token, opts \\ []) do
    path = "payment_methods/any/" <> token

    with {:ok, payload} <- HTTP.get(path, opts) do
      {:ok, new(payload)}
    end
  end

  defp new(%{"android_pay_card" => android_pay_card}) do
    AndroidPayCard.new(android_pay_card)
  end

  defp new(%{"apple_pay_card" => apple_pay_card}) do
    ApplePayCard.new(apple_pay_card)
  end

  defp new(%{"credit_card" => credit_card}) do
    CreditCard.new(credit_card)
  end

  defp new(%{"paypal_account" => paypal_account}) do
    PaypalAccount.new(paypal_account)
  end

  defp new(%{"us_bank_account" => us_bank_account}) do
    UsBankAccount.new(us_bank_account)
  end

  defp new(%{"venmo_account" => venmo_account}) do
    VenmoAccount.new(venmo_account)
  end

  # Raising for an unknown type would hide that the request succeeded
  defp new(payload) when map_size(payload) == 1 do
    [{type, details}] = Map.to_list(payload)

    details
    |> Map.merge(%{"type" => type, "details" => details})
    |> UnknownPaymentMethod.new()
  end
end
