defmodule Braintree.PaymentMethodNonce do
  @moduledoc """
  Create and find payment method nonces for existing payment methods.
  """

  use Braintree.Construction

  alias Braintree.HTTP

  @type t :: %__MODULE__{
          default: boolean() | nil,
          description: String.t() | nil,
          nonce: String.t() | nil,
          three_d_secure_info: String.t() | nil,
          type: String.t() | nil,
          details: map() | nil,
          is_locked: boolean(),
          consumed: boolean(),
          security_questions: [map()] | nil
        }

  defstruct default: nil,
            description: nil,
            nonce: nil,
            three_d_secure_info: nil,
            type: nil,
            is_locked: false,
            details: nil,
            consumed: false,
            security_questions: nil

  @doc """
  Create a payment method nonce from a payment method token.

  ## Example

      {:ok, payment_method_nonce} = Braintree.PaymentMethodNonce.create("token")

      payment_method_nonce.type # "CreditCard"
  """
  @spec create(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(payment_method_token, opts \\ []) do
    path = "payment_methods/#{payment_method_token}/nonces"

    with {:ok, payload} <- HTTP.post(path, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Find a payment method nonce, or return an error if the nonce is invalid.

  ## Example

      {:ok, payment_method_nonce} = Braintree.PaymentMethodNonce.find("nonce")

      payment_method_nonce.type # "CreditCard"
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(nonce, opts \\ []) do
    path = "payment_method_nonces/" <> nonce

    with {:ok, payload} <- HTTP.get(path, opts) do
      {:ok, new(payload)}
    end
  end

  @doc false
  @spec new(map()) :: t()
  def new(%{"payment_method_nonce" => map}) do
    super(map)
  end
end
