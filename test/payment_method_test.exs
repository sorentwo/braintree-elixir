defmodule Braintree.PaymentMethodTest do
  use ExUnit.Case, async: true

  alias Braintree.{HTTP, PaymentMethod, UnknownPaymentMethod}

  test "types without a dedicated struct are returned as unknown payment methods" do
    Req.Test.stub(HTTP, fn conn ->
      Plug.Conn.send_resp(conn, 200, """
      <sepa-debit-account>
        <token>abc123</token>
        <customer-id>123</customer-id>
        <default type="boolean">true</default>
        <last-4>1234</last-4>
      </sepa-debit-account>
      """)
    end)

    for result <- [
          PaymentMethod.create(%{customer_id: "123"}),
          PaymentMethod.find("abc123"),
          PaymentMethod.update("abc123", %{})
        ] do
      assert {:ok, %UnknownPaymentMethod{} = payment_method} = result
      assert payment_method.type == "sepa_debit_account"
      assert payment_method.token == "abc123"
      assert payment_method.customer_id == "123"
      assert payment_method.default
      assert payment_method.details.last_4 == "1234"
    end
  end
end
