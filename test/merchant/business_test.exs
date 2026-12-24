defmodule Braintree.Merchant.BusinessTest do
  use ExUnit.Case, async: true

  alias Braintree.Merchant.Business

  test "new/1 with address" do
    business =
      Business.new(%{
        "address" => %{"street_address" => "101 N Main St"},
        "legal_name" => "Ladders.io"
      })

    assert business.legal_name == "Ladders.io"
    assert business.address.street_address == "101 N Main St"
  end
end
