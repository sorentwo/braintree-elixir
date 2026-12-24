defmodule Braintree.Webhook do
  @moduledoc """
  Verify and parse Braintree webhook notifications.
  """

  alias Braintree.Webhook.Validation

  @doc """
  Verify a webhook's signature and decode its payload.

  Braintree sends the `bt_signature` and `bt_payload` as form params. The decoded payload is an
  XML document, and is returned as a string.

  ## Options

  * `:public_key` - Overrides the configured `public_key`
  * `:private_key` - Overrides the configured `private_key`

  ## Example

      def webhook(conn, %{"bt_signature" => signature, "bt_payload" => payload}) do
        case Braintree.Webhook.parse(signature, payload) do
          {:ok, %{"payload" => xml}} -> handle_notification(conn, xml)
          {:error, reason} -> send_resp(conn, 400, reason)
        end
      end
  """
  @spec parse(String.t() | nil, String.t() | nil, Keyword.t()) ::
          {:ok, map()} | {:error, String.t()}
  def parse(signature, payload, opts \\ [])
  def parse(nil, _payload, _opts), do: {:error, "Signature cannot be nil"}
  def parse(_sig, nil, _opts), do: {:error, "Payload cannot be nil"}

  def parse(sig, payload, opts) do
    with :ok <- Validation.validate_signature(sig, payload, opts),
         {:ok, decoded} <- Base.decode64(payload, ignore: :whitespace) do
      {:ok, %{"payload" => decoded, "signature" => sig}}
    else
      :error -> {:error, "Could not decode payload"}
      {:error, error_msg} -> {:error, error_msg}
    end
  end
end
