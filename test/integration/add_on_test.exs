defmodule Braintree.Integration.AddOnTest do
  use Braintree.Test.Support.RecordedCase

  alias Braintree.AddOn

  test "all/0 fetches all add ons" do
    {:ok, [%AddOn{} = add_on | _]} = AddOn.all()

    assert add_on
    assert add_on.id
    assert add_on.kind
    assert add_on.name
    refute add_on.amount == 0
  end
end
