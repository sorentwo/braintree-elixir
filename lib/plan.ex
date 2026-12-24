defmodule Braintree.Plan do
  @moduledoc """
  Manage the recurring billing plans in a merchant account.

  For additional reference see:
  https://developers.braintreepayments.com/reference/request/plan/all/ruby
  """

  use Braintree.Construction, wrapper: "plan"

  alias Braintree.HTTP

  @type t :: %__MODULE__{
          id: String.t() | nil,
          add_ons: [map()],
          balance: String.t() | nil,
          billing_day_of_month: integer() | nil,
          billing_frequency: integer() | nil,
          created_at: String.t() | nil,
          currency_iso_code: String.t() | nil,
          description: String.t() | nil,
          discounts: [map()],
          name: String.t() | nil,
          number_of_billing_cycles: integer() | nil,
          price: String.t() | nil,
          trial_duration: integer() | nil,
          trial_duration_unit: String.t() | nil,
          trial_period: boolean() | nil,
          updated_at: String.t() | nil
        }

  defstruct id: nil,
            add_ons: [],
            balance: nil,
            billing_day_of_month: nil,
            billing_frequency: nil,
            created_at: nil,
            currency_iso_code: nil,
            description: nil,
            discounts: [],
            name: nil,
            number_of_billing_cycles: nil,
            price: nil,
            trial_duration: nil,
            trial_duration_unit: nil,
            trial_period: nil,
            updated_at: nil

  @doc """
  Get a list of all the plans in the merchant account.

  If there are no plans an empty list is returned.

  ## Example

      {:ok, plans} = Braintree.Plan.all()
  """
  @spec all(Keyword.t()) :: {:ok, [t()]} | HTTP.error()
  def all(opts \\ []) do
    with {:ok, %{"plans" => plans}} <- HTTP.get("plans", opts) do
      {:ok, new(plans)}
    end
  end

  @doc """
  Create a plan in the merchant account.

  ## Example

      {:ok, plan} = Braintree.Plan.create(%{
        name: "a plan",
        billing_frequency: 3,
        currency_iso_code: "USD",
        price: "10.00"
      })
  """
  @spec create(map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def create(params, opts \\ []) do
    with {:ok, %{"plan" => plan}} <- HTTP.post("plans", %{plan: params}, opts) do
      {:ok, new(plan)}
    end
  end

  @doc """
  Find a plan using its ID.

  If there is no plan with the specified ID, `{:error, :not_found}` is returned.

  ## Example

      {:ok, plan} = Braintree.Plan.find("plan_id")
  """
  @spec find(String.t(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def find(id, opts \\ []) when is_binary(id) do
    with {:ok, %{"plan" => plan}} <- HTTP.get("plans/#{id}", opts) do
      {:ok, new(plan)}
    end
  end

  @doc """
  Update a plan using its ID along with new attributes.

  If there is no plan with the specified ID, `{:error, :not_found}` is returned.

  ## Example

      {:ok, plan} = Braintree.Plan.update("plan_id", %{name: "new name"})

      plan.name # "new name"
  """
  @spec update(String.t(), map(), Keyword.t()) :: {:ok, t()} | HTTP.error()
  def update(id, params, opts \\ []) when is_binary(id) and is_map(params) do
    with {:ok, %{"plan" => plan}} <- HTTP.put("plans/#{id}", %{plan: params}, opts) do
      {:ok, new(plan)}
    end
  end

  @doc """
  Delete a plan using its ID.

  A plan can't be deleted if it has any former or current subscriptions associated with it.
  If there is no plan with the specified ID, `{:error, :not_found}` is returned.

  ## Example

      :ok = Braintree.Plan.delete("plan_id")
  """
  @spec delete(String.t(), Keyword.t()) :: :ok | HTTP.error()
  def delete(id, opts \\ []) when is_binary(id) do
    with {:ok, _response} <- HTTP.delete("plans/#{id}", opts) do
      :ok
    end
  end
end
