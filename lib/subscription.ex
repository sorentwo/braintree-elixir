defmodule Braintree.Subscription do
  @moduledoc """
  Manage customer subscriptions to recurring billing plans.

  For additional reference see:
  https://developers.braintreepayments.com/reference/request/subscription/create/ruby
  """

  use Braintree.Construction

  alias Braintree.{AddOn, HTTP, Search, Transaction}

  @type t :: %__MODULE__{
          id: String.t() | nil,
          plan_id: String.t() | nil,
          balance: String.t() | nil,
          billing_day_of_month: integer() | nil,
          billing_period_end_date: String.t() | nil,
          billing_period_start_date: String.t() | nil,
          created_at: String.t() | nil,
          current_billing_cycle: integer() | nil,
          days_past_due: integer() | nil,
          descriptor: map() | nil,
          failure_count: integer() | nil,
          first_billing_date: String.t() | nil,
          merchant_account_id: String.t() | nil,
          never_expires: boolean() | nil,
          next_bill_amount: String.t() | nil,
          next_billing_date: String.t() | nil,
          next_billing_period_amount: String.t() | nil,
          number_of_billing_cycles: integer() | nil,
          paid_through_date: String.t() | nil,
          payment_method_token: String.t() | nil,
          price: String.t() | nil,
          status: String.t() | nil,
          trial_duration: integer() | nil,
          trial_duration_unit: String.t() | nil,
          trial_period: boolean() | nil,
          updated_at: String.t() | nil,
          add_ons: [AddOn.t()],
          discounts: [map()],
          transactions: [Transaction.t()],
          status_history: [map()]
        }

  defstruct id: nil,
            plan_id: nil,
            balance: nil,
            billing_day_of_month: nil,
            billing_period_end_date: nil,
            billing_period_start_date: nil,
            created_at: nil,
            current_billing_cycle: nil,
            days_past_due: nil,
            descriptor: nil,
            failure_count: nil,
            first_billing_date: nil,
            merchant_account_id: nil,
            never_expires: nil,
            next_bill_amount: nil,
            next_billing_date: nil,
            next_billing_period_amount: nil,
            number_of_billing_cycles: nil,
            paid_through_date: nil,
            payment_method_token: nil,
            price: nil,
            status: nil,
            trial_duration: nil,
            trial_duration_unit: nil,
            trial_period: nil,
            updated_at: nil,
            add_ons: [],
            discounts: [],
            transactions: [],
            status_history: []

  @doc """
  Create a subscription, or return an error response after failed validation.

  ## Example

      {:ok, subscription} = Braintree.Subscription.create(%{
        payment_method_token: "token",
        plan_id: "starter"
      })
  """
  @spec create(map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(params \\ %{}, opts \\ []) do
    with {:ok, payload} <- HTTP.post("subscriptions", %{subscription: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Find a subscription using its ID.

  ## Example

      {:ok, subscription} = Braintree.Subscription.find("subscription_id")
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(subscription_id, opts \\ []) do
    with {:ok, payload} <- HTTP.get("subscriptions/#{subscription_id}", opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Cancel a subscription using its ID.

  A canceled subscription cannot be reactivated, you would need to create a new one.

  ## Example

      {:ok, subscription} = Braintree.Subscription.cancel("subscription_id")

      subscription.status # "Canceled"
  """
  @spec cancel(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def cancel(subscription_id, opts \\ []) do
    with {:ok, payload} <- HTTP.put("subscriptions/#{subscription_id}/cancel", opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Manually retry charging a past due subscription.

  The subscription balance is used by default. To charge a different amount, you can
  optionally specify the amount for the transaction.

  A successful manual retry of a past due subscription will **always** reduce the balance
  of that subscription to $0, regardless of the amount of the retry.

  ## Example

      {:ok, transaction} = Braintree.Subscription.retry_charge("subscription_id")

  Charge a specific amount:

      {:ok, transaction} = Braintree.Subscription.retry_charge("subscription_id", "24.00")
  """
  @spec retry_charge(String.t(), String.t() | nil, Keyword.t()) ::
          {:ok, Transaction.t()} | HTTP.error()
  def retry_charge(subscription_id, amount \\ nil, opts \\ []) do
    Transaction.sale(%{amount: amount, subscription_id: subscription_id}, opts)
  end

  @doc """
  Update a subscription using its ID along with new attributes.

  The same validations apply as when creating a subscription. Any attribute not passed will
  remain unchanged.

  ## Example

      {:ok, subscription} = Braintree.Subscription.update("subscription_id", %{
        plan_id: "new_plan_id"
      })

      subscription.plan_id # "new_plan_id"
  """
  @spec update(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(id, params, opts \\ []) when is_binary(id) and is_map(params) do
    with {:ok, payload} <- HTTP.put("subscriptions/" <> id, %{subscription: params}, opts) do
      {:ok, new(payload)}
    end
  end

  @doc """
  Search for subscriptions using a map of search parameters.

  Returns `{:error, :not_found}` when nothing matches.

  ## Example

      {:ok, subscriptions} = Braintree.Subscription.search(%{plan_id: %{is: "starter"}})
  """
  @spec search(map(), Keyword.t()) :: {:ok, [t()]} | HTTP.error()
  def search(params, opts \\ []) when is_map(params) do
    Search.perform(params, "subscriptions", &new/1, opts)
  end

  @doc """
  Convert a map, or list of maps, into `Subscription` structs.

  Nested add-ons and transactions are converted to structs as well.

  ## Example

      subscription =
        Braintree.Subscription.new(%{
          "plan_id" => "business",
          "status" => "Active"
        })

      subscription.status # "Active"
  """
  @spec new([map()]) :: [t()]
  @spec new(map()) :: t()
  def new(%{"subscription" => map}) do
    new(map)
  end

  def new(map) when is_map(map) do
    subscription = super(map)

    add_ons = AddOn.new(subscription.add_ons)
    transactions = Transaction.new(subscription.transactions)

    %{subscription | add_ons: add_ons, transactions: transactions}
  end

  def new(list) when is_list(list) do
    Enum.map(list, &new/1)
  end
end
