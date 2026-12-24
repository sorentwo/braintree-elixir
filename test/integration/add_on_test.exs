defmodule Braintree.Integration.AddOnTest do
  use Braintree.RecordedCase, async: true

  alias Braintree.AddOn

  test "all/0 fetches all add ons" do
    {:ok, [%AddOn{} = add_on | _]} = AddOn.all()

    assert add_on
    assert add_on.id
    assert add_on.kind
    assert add_on.name
    assert add_on.never_expires
    refute add_on.amount == 0
  end
end
