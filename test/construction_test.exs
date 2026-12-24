defmodule Braintree.ConstructionTest do
  use ExUnit.Case, async: true

  @wrappers [
    {Braintree.AddOn, "add_on"},
    {Braintree.Address, "address"},
    {Braintree.AndroidPayCard, "android_pay_card"},
    {Braintree.ApplePayCard, "apple_pay_card"},
    {Braintree.CreditCard, "credit_card"},
    {Braintree.CreditCardVerification, "credit_card_verification"},
    {Braintree.Customer, "customer"},
    {Braintree.Discount, "discount"},
    {Braintree.Merchant.Account, "merchant_account"},
    {Braintree.PaymentMethodNonce, "payment_method_nonce"},
    {Braintree.PaypalAccount, "paypal_account"},
    {Braintree.Plan, "plan"},
    {Braintree.Subscription, "subscription"},
    {Braintree.Transaction, "transaction"},
    {Braintree.UsBankAccount, "us_bank_account"},
    {Braintree.VenmoAccount, "venmo_account"}
  ]

  for {module, wrapper} <- @wrappers do
    test "#{inspect(module)}.new/1 accepts wrapped, unwrapped, and lists of maps" do
      params = %{"created_at" => "today", "description" => "words", "status" => "active"}
      struct = unquote(module).new(params)

      refute struct == unquote(module).new(%{})
      assert struct == unquote(module).new(%{unquote(wrapper) => params})
      assert [struct, struct] == unquote(module).new([params, %{unquote(wrapper) => params}])
    end
  end

  test "TransactionLineItem.new/1 accepts wrapped, unwrapped, and lists of maps" do
    params = %{"name" => "item"}

    assert %{name: "item"} = Braintree.TransactionLineItem.new(params)
    assert [%{name: "item"}] = Braintree.TransactionLineItem.new([params])
    assert [%{name: "item"}] = Braintree.TransactionLineItem.new(%{"line_items" => [params]})
  end
end
