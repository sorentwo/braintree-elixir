defmodule Braintree.PaypalAccountTest do
  use ExUnit.Case, async: true

  alias Braintree.PaypalAccount

  test "new/1 includes whether the account was initiated by a channel" do
    assert PaypalAccount.new(%{"is_channel_initiated" => true}).is_channel_initiated
    refute PaypalAccount.new(%{"is_channel_initiated" => false}).is_channel_initiated
  end
end
