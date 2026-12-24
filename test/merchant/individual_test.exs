defmodule Braintree.Merchant.IndividualTest do
  use ExUnit.Case, async: true

  alias Braintree.Merchant.Individual

  test "new/1 with address" do
    individual =
      Individual.new(%{
        "address" => %{"street_address" => "101 N Main St"},
        "first_name" => "Jenna"
      })

    assert individual.first_name == "Jenna"
    assert individual.address.street_address == "101 N Main St"
  end
end
