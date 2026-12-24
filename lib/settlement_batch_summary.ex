defmodule Braintree.SettlementBatchSummary do
  @moduledoc """
  The settlement batch summary displays the total sales and credits for each
  batch for a particular date. The transactions can be grouped by a single
  custom field's values.

  For additional reference see:
  https://developers.braintreepayments.com/reference/request/settlement-batch-summary/generate/ruby
  """

  use Braintree.Construction

  import Braintree.Util, only: [atomize: 1]

  alias Braintree.HTTP

  defmodule Record do
    @moduledoc """
    A record contains the totals for a group of transactions in a summary.
    """

    @type t :: %__MODULE__{
            card_type: String.t() | nil,
            count: non_neg_integer() | String.t(),
            merchant_account_id: String.t() | nil,
            kind: String.t() | nil,
            amount_settled: String.t() | nil
          }

    defstruct card_type: nil,
              count: "0",
              merchant_account_id: nil,
              kind: nil,
              amount_settled: nil

    @doc """
    Convert a map, or list of maps, into `Record` structs.

    When a custom field was used for grouping it is included in the record, under the
    name of the field.
    """
    @spec new([map()]) :: [t()]
    @spec new(map()) :: t()
    def new(params) when is_map(params) do
      atomized = atomize(params)
      summary = Construction.new(__MODULE__, params)

      case Map.keys(atomized) -- Map.keys(summary) do
        [custom_key] -> Map.put(summary, custom_key, atomized[custom_key])
        _ -> summary
      end
    end

    def new(params) when is_list(params) do
      Enum.map(params, &new/1)
    end
  end

  @type t :: %__MODULE__{records: [Record.t()]}

  defstruct records: []

  @doc """
  Generate a report of all settlements for a particular date.

  Results may be grouped by a custom field, in which case each record includes the value
  under the name of the field.

  ## Example

      {:ok, summary} = Braintree.SettlementBatchSummary.generate("2016-09-05")

  Group by a custom field:

      {:ok, summary} = Braintree.SettlementBatchSummary.generate("2016-09-05", "custom_field_1")
  """
  @spec generate(String.t(), String.t() | nil, Keyword.t()) :: {:ok, t()} | HTTP.error()
  def generate(settlement_date, custom_field \\ nil, opts \\ []) do
    criteria = build_criteria(settlement_date, custom_field)
    params = %{settlement_batch_summary: criteria}

    with {:ok, payload} <- HTTP.post("settlement_batch_summary", params, opts) do
      %{"settlement_batch_summary" => summary} = payload

      {:ok, new(summary)}
    end
  end

  defp build_criteria(settlement_date, nil) do
    %{settlement_date: settlement_date}
  end

  defp build_criteria(settlement_date, custom_field) do
    %{settlement_date: settlement_date, group_by_custom_field: custom_field}
  end

  @doc """
  Convert a map containing records into a `SettlementBatchSummary` struct with a list of
  `Record` structs.

  ## Example

      summary = Braintree.SettlementBatchSummary.new(%{"records" => [%{"kind" => "sale"}]})
  """
  @spec new(map()) :: t()
  def new(%{"records" => records}) do
    struct(__MODULE__, records: Record.new(records))
  end
end
