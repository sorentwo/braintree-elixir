defmodule Braintree.Merchant.FundingTest do
  use ExUnit.Case, async: true

  alias Braintree.Merchant.Funding

  test "new/1 creates struct" do
    funding = Funding.new(%{"descriptor" => "descriptor"})

    assert funding.descriptor == "descriptor"
  end
end
