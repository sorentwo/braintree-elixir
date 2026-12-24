defmodule Braintree.Integration.SettlementBatchSummaryTest do
  use Braintree.RecordedCase, async: true

  alias Braintree.SettlementBatchSummary, as: Summary

  test "generate/1 displays total sales and credits for a period" do
    {:ok, %Summary{} = summary} = Summary.generate("2026-12-23")

    assert [%Summary.Record{} | _] = summary.records
    assert Enum.all?(summary.records, & &1.amount_settled)
  end
end
