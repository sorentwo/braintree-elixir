defmodule Braintree.Webhook.Digest do
  @moduledoc """
  Compute and compare the digests used to sign webhooks.
  """

  @doc """
  Compare two strings in constant time, to prevent timing attacks.
  """
  @spec secure_compare(String.t(), String.t()) :: boolean()
  def secure_compare(left, right) when is_binary(left) and is_binary(right) do
    Plug.Crypto.secure_compare(left, right)
  end

  def secure_compare(_, _), do: false

  @doc """
  Compute a hex-encoded digest of a message, for comparison with the signature of a webhook.
  """
  @spec hexdigest(String.t() | nil, String.t() | nil) :: String.t()
  def hexdigest(nil, _), do: ""
  def hexdigest(_, nil), do: ""

  def hexdigest(private_key, message) do
    key_digest = :crypto.hash(:sha, private_key)

    :sha
    |> hmac(key_digest, message)
    |> Base.encode16(case: :lower)
  end

  if System.otp_release() >= "22" do
    defp hmac(digest, key, data), do: :crypto.mac(:hmac, digest, key, data)
  else
    defp hmac(digest, key, data), do: :crypto.hmac(digest, key, data)
  end
end
