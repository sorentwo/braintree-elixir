defmodule Braintree.SearchTest do
  use ExUnit.Case, async: true

  alias Braintree.{Customer, HTTP, Search}

  describe "perform/4" do
    test "combines records from every page in order" do
      stub_search(fn ids ->
        customers = Enum.map(ids, &customer_xml/1)

        {200, "<customers type=\"collection\">#{customers}</customers>"}
      end)

      assert {:ok, customers} = Search.perform(%{}, "customers", &Customer.new/1)
      assert ["1", "2", "3", "4", "5"] == Enum.map(customers, & &1.id)
    end

    test "returns the error and stops when fetching a page fails" do
      caller = self()

      stub_search(fn
        ["3", "4"] ->
          {500, ""}

        ids ->
          send(caller, {:fetched, ids})
          {200, "<customers type=\"collection\">#{Enum.map(ids, &customer_xml/1)}</customers>"}
      end)

      assert {:error, :server_error} = Search.perform(%{}, "customers", &Customer.new/1)
      assert_received {:fetched, ["1", "2"]}
      refute_received {:fetched, _}
    end
  end

  defp customer_xml(id), do: "<customer><id>#{id}</id><company>Soren</company></customer>"

  defp stub_search(page_fun) do
    Req.Test.stub(HTTP, fn conn ->
      {status, body} =
        case Path.basename(conn.request_path) do
          "advanced_search_ids" ->
            items = Enum.map(1..5, &"<item>#{&1}</item>")

            {200,
             """
             <search-results>
               <page-size type="integer">2</page-size>
               <ids type="array">#{items}</ids>
             </search-results>
             """}

          "advanced_search" ->
            body = conn |> Req.Test.raw_body() |> IO.iodata_to_binary()

            ~r"<item>\s*(\d+)\s*</item>"
            |> Regex.scan(body, capture: :all_but_first)
            |> List.flatten()
            |> page_fun.()
        end

      Plug.Conn.send_resp(conn, status, :zlib.gzip(body))
    end)
  end
end
