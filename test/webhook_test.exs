defmodule Braintree.WebhookTest do
  use ExUnit.Case, async: true

  alias Braintree.Webhook
  alias Braintree.Webhook.Digest
  alias Braintree.WebhookTestHelper

  describe "Webhook#parse/2" do
    setup do
      %{"bt_payload" => _payload, "bt_signature" => _signature} =
        WebhookTestHelper.sample_notification("check", nil, "source_merchant_123")
    end

    test "returns decoded payload tuple with valid signature and payload", %{
      "bt_payload" => payload,
      "bt_signature" => signature
    } do
      assert {:ok, parsed} = Webhook.parse(signature, payload)

      assert parsed["payload"] =~ "<notification>"
      assert parsed["payload"] =~ "<kind>check</kind>"
      assert parsed["signature"] =~ ~r/\w{18}|\w{40}/
    end

    test "returns an error when the payload can't be decoded" do
      payload = "not base64"
      signature = "public|" <> Digest.hexdigest("private", payload)

      assert {:error, "Could not decode payload"} =
               Webhook.parse(signature, payload, public_key: "public", private_key: "private")
    end

    test "returns validation errors", %{"bt_payload" => payload, "bt_signature" => signature} do
      assert {:error, "No matching public key"} = Webhook.parse("fake_signature", payload)
      assert {:error, "Signature cannot be nil"} = Webhook.parse(nil, payload)
      assert {:error, "Payload cannot be nil"} = Webhook.parse(signature, nil)
    end
  end
end
