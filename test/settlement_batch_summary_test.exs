defmodule Braintree.SettlementBatchSummaryTest do
  use ExUnit.Case, async: true

  alias Braintree.HTTP
  alias Braintree.SettlementBatchSummary, as: Summary

  describe "new/1" do
    test "creates a struct with record structs" do
      records = [
        %{
          "card_type" => "MasterCard",
          "kind" => "sale",
          "count" => "12",
          "custom_field" => "value"
        }
      ]

      summary = Summary.new(%{"records" => records})

      [record] = summary.records

      assert record.card_type == "MasterCard"
      assert record.count == "12"
      assert record.kind == "sale"
      assert record.custom_field == "value"
    end
  end

  describe "generate/3" do
    test "includes the value of the custom field used for grouping" do
      Req.Test.stub(HTTP, fn conn ->
        Plug.Conn.send_resp(conn, 200, """
        <settlement-batch-summary>
          <records type="array">
            <record><kind>sale</kind><store-name>Boston</store-name></record>
            <record><kind>sale</kind><store-name nil="true"/></record>
          </records>
        </settlement-batch-summary>
        """)
      end)

      assert {:ok, summary} = Summary.generate("2026-12-23", "store_name")

      assert [%Summary.Record{custom_field: "Boston"}, %Summary.Record{custom_field: nil}] =
               summary.records

      refute Enum.any?(summary.records, &Map.has_key?(&1, :store_name))
    end
  end
end
