defmodule Braintree.Integration.SubscriptionTest do
  use Braintree.Test.Support.RecordedCase

  alias Braintree.{Customer, Plan, Subscription}

  def create_test_subscription(price) do
    {:ok, customer} = Customer.create(%{payment_method_nonce: "fake-valid-nonce"})
    [card] = customer.credit_cards
    Subscription.create(%{payment_method_token: card.token, plan_id: "starter", price: price})
  end

  test "create/1 with a plan_id and add_ons" do
    assert {:ok, plan} =
             Plan.create(%{
               name: "add_on_plan",
               billing_frequency: 1,
               currency_iso_code: "USD",
               price: "17.00",
               add_ons: %{add: [%{inherited_from_id: "silver"}, %{inherited_from_id: "bronze"}]}
             })

    assert {:ok, customer} = Customer.create(%{payment_method_nonce: "fake-valid-nonce"})
    [card] = customer.credit_cards

    add_ons = %{
      add: [%{inherited_from_id: "gold"}],
      update: [%{existing_id: "silver", quantity: 2}],
      remove: ["bronze"]
    }

    assert {:ok, subscription} =
             Subscription.create(%{
               payment_method_token: card.token,
               plan_id: plan.id,
               add_ons: add_ons
             })

    assert ["gold", "silver"] = subscription.add_ons |> Enum.map(& &1.id) |> Enum.sort()
  end

  test "find/1 with a subscription_id" do
    {:ok, subscription} = create_test_subscription("21.00")
    assert {:ok, subscription} = Subscription.find(subscription.id)

    assert subscription.plan_id == "starter"
    assert %Subscription{} = subscription
  end

  test "cancel/1 with a subscription_id" do
    {:ok, subscription} = create_test_subscription("22.00")
    assert {:ok, subscription} = Subscription.cancel(subscription.id)

    assert subscription.status == "Canceled"
    assert %Subscription{} = subscription
  end

  test "retry_charge/1" do
    {:ok, subscription} = create_test_subscription("23.00")

    assert {:error, error} = Subscription.retry_charge(subscription.id)
    assert error.message =~ "Subscription status must be Past Due in order to retry."
  end

  test "update/2 with a subscription_id" do
    {:ok, subscription} = create_test_subscription("24.00")

    assert {:ok, subscription} =
             Subscription.update(subscription.id, %{
               plan_id: "business",
               price: "16.99"
             })

    assert subscription.plan_id == "business"
    assert subscription.price == "16.99"
  end

  describe "search/1" do
    test "returns not found if no result" do
      assert {:error, :not_found} = Subscription.search(%{plan_id: %{is: "invalid-starter"}})
    end
  end
end
