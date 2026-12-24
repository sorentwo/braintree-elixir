defmodule Braintree.Integration.DiscountTest do
  use Braintree.RecordedCase, async: true

  alias Braintree.Discount

  describe "all/0" do
    test "it gets a successful listing of discounts" do
      {:ok, _any} = Discount.all()
    end
  end
end
