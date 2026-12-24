defmodule Braintree.Test.Support.RecordedCase do
  @moduledoc false

  use ExUnit.CaseTemplate

  @fixtures Path.expand("../fixtures", __DIR__)

  # Each test has a fixture with the requests it makes, in order, and Braintree's responses. A test
  # fails if it makes a different request, an extra request, or doesn't make all of them.
  setup context do
    Req.Test.verify_on_exit!()

    for exchange <- load_exchanges(context) do
      Req.Test.expect(__MODULE__, &respond(&1, exchange))
    end

    Braintree.put_env(:http_options, plug: {Req.Test, __MODULE__})
    on_exit(fn -> Application.delete_env(:braintree, :http_options) end)
  end

  defp load_exchanges(context) do
    [_note | exchanges] =
      context
      |> fixture_path()
      |> File.read!()
      |> String.split(~r/^>>> /m)

    for exchange <- exchanges do
      [request, response] = String.split(exchange, ~r/^<<< /m)
      [target, request_body] = String.split(request, "\n", parts: 2)
      [method, path] = String.split(target, " ")
      [status, response_body] = String.split(response, "\n", parts: 2)

      %{
        request: {method, path, String.trim(request_body)},
        status: String.to_integer(status),
        body: String.trim(response_body)
      }
    end
  end

  defp fixture_path(context) do
    group = Path.basename(context.file, "_test.exs")

    name =
      context.test
      |> to_string()
      |> String.replace_prefix("test ", "")
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9]+/, "_")
      |> String.trim("_")

    Path.join([@fixtures, group, name <> ".xml"])
  end

  defp respond(conn, exchange) do
    "/merchants/test/" <> path = conn.request_path
    body = conn |> Req.Test.raw_body() |> IO.iodata_to_binary() |> String.trim()

    assert {conn.method, path, body} == exchange.request

    Plug.Conn.send_resp(conn, exchange.status, :zlib.gzip(exchange.body))
  end
end
