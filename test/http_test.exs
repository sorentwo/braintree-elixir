defmodule Braintree.HTTPTest do
  use ExUnit.Case, async: true

  import Braintree.ServerHelper
  import ExUnit.CaptureLog

  alias Braintree.{ErrorResponse, HTTP}

  defmodule Handler do
    def attach do
      :telemetry.attach_many(
        {__MODULE__, self()},
        [
          [:braintree, :request, :start],
          [:braintree, :request, :stop],
          [:braintree, :request, :error],
          [:braintree, :request, :exception]
        ],
        &__MODULE__.echo_event/4,
        %{caller: self()}
      )
    end

    # Handlers are global, and run in the process that made the request
    def echo_event(event, measurements, metadata, %{caller: caller}) do
      if self() == caller, do: send(caller, {:event, event, measurements, metadata})
    end
  end

  test "build_url/2 builds a url from application config without options" do
    assert HTTP.build_url("customer", []) =~
             "sandbox.braintreegateway.com/merchants/test/customer"
  end

  test "build_url/2 builds a url from provided options" do
    assert HTTP.build_url("customer", environment: "production", merchant_id: "opts_merchant_id") =~
             "api.braintreegateway.com/merchants/opts_merchant_id/customer"
  end

  test "encode_body/1 converts the request body to xml" do
    params = %{company: "Soren", first_name: "Parker"}

    assert [xml_tag | nodes] = params |> HTTP.encode_body() |> String.split("\n")

    assert xml_tag == ~s|<?xml version="1.0" encoding="UTF-8" ?>|
    assert ~s|<company>Soren</company>| in nodes
    assert ~s|<first-name>Parker</first-name>| in nodes
  end

  test "encode_body/1 ignores empty bodies" do
    assert HTTP.encode_body("") == ""
    assert HTTP.encode_body(%{}) == ""
  end

  test "decode_body/1 converts the request back from xml" do
    xml =
      compress(~s|<?xml version="1.0" encoding="UTF-8" ?>\n<company><name>Soren</name></company>|)

    assert HTTP.decode_body(xml) == {:ok, %{"company" => %{"name" => "Soren"}}}
  end

  test "decode_body/1 safely handles empty responses" do
    assert HTTP.decode_body(compress("")) == {:ok, %{}}
    assert HTTP.decode_body(compress(" ")) == {:ok, %{}}
  end

  test "decode_body/1 logs unhandled errors" do
    assert capture_log(fn ->
             HTTP.decode_body("asdf")
           end) =~ "unprocessable response"
  end

  test "build_options/1 sets default options" do
    options = HTTP.build_options(http_options: [])

    assert options[:receive_timeout] == 30_000
    assert options[:connect_options][:timeout] == 10_000
    assert options[:retry] == false
    assert options[:redirect] == false
  end

  test "build_options/1 allows overriding timeout defaults" do
    http_options = [receive_timeout: 15_000, connect_options: [timeout: 5_000]]

    options = HTTP.build_options(http_options: http_options)

    assert options[:receive_timeout] == 15_000
    assert options[:connect_options][:timeout] == 5_000
  end

  test "build_options/1 uses application config without options" do
    assert HTTP.build_options([])[:plug] == {Req.Test, Braintree.HTTP}
  end

  test "build_options/1 merges custom options with defaults" do
    http_options = [custom_option: :value, connect_options: [transport_opts: [inet6: true]]]

    options =
      HTTP.build_options(
        http_options: http_options,
        url: "https://api.braintreegateway.com/merchants/123foo/"
      )

    assert options[:custom_option] == :value
    assert options[:receive_timeout] == 30_000
    assert options[:connect_options][:timeout] == 10_000

    assert %{inet6: true, cacertfile: _, verify: :verify_peer} =
             Map.new(options[:connect_options][:transport_opts])
  end

  test "build_options/1 adds the cacertfile for production and sandbox" do
    for host <- ["api.braintreegateway.com", "api.sandbox.braintreegateway.com"] do
      options = HTTP.build_options(url: "https://#{host}/merchants/123foo/")

      assert %{cacertfile: cacertfile, verify: :verify_peer} =
               Map.new(options[:connect_options][:transport_opts])

      assert File.exists?(cacertfile)
    end
  end

  test "build_options/1 does not add the cacertfile for other endpoints" do
    options = HTTP.build_options(url: "http://localhost:5000/merchants/123foo/")

    assert options[:connect_options][:transport_opts] == []
  end

  describe "request/3" do
    test "unauthorized response" do
      Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, 401, ""))

      assert {:error, :unauthorized} = HTTP.request(:get, "customers")
    end

    test "returns an error for any unsuccessful status" do
      for {status, reason} <- [
            {408, :request_timeout},
            {418, :unexpected_status},
            {505, :unexpected_status},
            {520, :unexpected_status}
          ] do
        Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, status, ""))

        assert {:error, reason} == HTTP.request(:post, "transactions")
      end
    end

    test "decodes responses that aren't compressed" do
      Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, 200, "<company><name>Soren</name></company>"))

      assert {:ok, %{"company" => %{"name" => "Soren"}}} = HTTP.request(:get, "company")
    end

    test "returns an empty map for an empty response" do
      Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, 200, ""))

      assert {:ok, %{}} == HTTP.request(:delete, "customers/123")
    end

    test "returns an error for successful responses that can't be decoded" do
      truncated = binary_part(compress("<company><name>Soren</name></company>"), 0, 20)

      for body <- ["not xml", "<company><name>", compress("not xml"), truncated] do
        Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, 201, body))

        assert capture_log(fn ->
                 assert {:error, :invalid_response} == HTTP.request(:post, "transactions")
               end) =~ "unprocessable response"
      end
    end

    test "returns an error response for a 422 that can't be decoded" do
      for body <- ["", "not xml", compress("<other>value</other>")] do
        Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, 422, body))

        capture_log(fn ->
          assert {:error, %ErrorResponse{message: "Unprocessable Entity"}} =
                   HTTP.request(:post, "transactions")
        end)
      end
    end
  end

  describe "request/4 against a local server" do
    test "encodes invalid path characters" do
      caller = self()

      port =
        start_server(fn conn ->
          send(caller, {:path, conn.request_path})
          Plug.Conn.send_resp(conn, 200, compress(""))
        end)

      opts = [http_options: [], sandbox_endpoint: "localhost:#{port}/"]

      for {path, expected} <- [{"a b", "a%20b"}, {"é", "%C3%A9"}, {"a%20b", "a%20b"}] do
        assert {:ok, _} = HTTP.request(:get, "customers/#{path}", %{}, opts)

        expected = "/test/customers/#{expected}"
        assert_receive {:path, ^expected}
      end
    end

    test "never retries or follows redirects" do
      caller = self()

      port =
        start_server(fn conn ->
          send(caller, {:request, conn.method, conn.request_path})

          conn
          |> Plug.Conn.put_resp_header("location", "/elsewhere")
          |> Plug.Conn.send_resp(String.to_integer(Path.basename(conn.request_path)), "")
        end)

      opts = [http_options: [], sandbox_endpoint: "http://localhost:#{port}/"]

      for {status, expected} <- [{302, {:ok, ""}}, {503, {:error, :service_unavailable}}] do
        assert expected == HTTP.request(:get, "status/#{status}", %{}, opts)

        path = "/test/status/#{status}"
        assert_received {:request, "GET", ^path}
        refute_received {:request, _, _}
      end
    end

    test "returns the reason when the connection fails" do
      opts = [http_options: [], sandbox_endpoint: "localhost:#{closed_port()}/"]

      assert {:error, :econnrefused} = HTTP.request(:get, "customers", %{}, opts)
    end
  end

  describe "telemetry events from request" do
    setup do
      Handler.attach()

      caller = self()
      on_exit(fn -> :telemetry.detach({Handler, caller}) end)
    end

    test "emits a start and stop message on a successful request" do
      for code <- [200, 422, 500] do
        body =
          case code do
            200 -> "<company><name>Soren</name></company>"
            _ -> "<api_error_response><message>Test Error</message></api_error_response>"
          end

        path = "foo#{code}"

        Req.Test.stub(HTTP, &Plug.Conn.send_resp(&1, code, compress(body)))

        HTTP.request(:post, path, %{})

        assert_received {:event, [:braintree, :request, :start], %{system_time: _},
                         %{method: :post, path: ^path}}

        assert_received {:event, [:braintree, :request, :stop], %{duration: _},
                         %{method: :post, path: ^path, http_status: ^code}}
      end
    end

    test "emits an error event when the request fails" do
      Req.Test.stub(HTTP, &Req.Test.transport_error(&1, :econnrefused))

      HTTP.request(:post, "foo", %{})

      assert_received {:event, [:braintree, :request, :start], %{system_time: _},
                       %{method: :post, path: "foo"}}

      assert_received {:event, [:braintree, :request, :error], %{duration: _},
                       %{method: :post, path: "foo", error: :econnrefused}}
    end

    test "emits an exception event when the request raises" do
      Req.Test.stub(HTTP, fn _conn -> raise "oops" end)

      assert_raise RuntimeError, "oops", fn -> HTTP.request(:post, "foo", %{}) end

      assert_received {:event, [:braintree, :request, :exception], %{duration: _},
                       %{
                         method: :post,
                         path: "foo",
                         kind: :error,
                         reason: %RuntimeError{message: "oops"},
                         stacktrace: [_ | _]
                       }}
    end
  end

  describe "build_headers/1" do
    test "including the library version in the user agent" do
      {_, user_agent} = List.keyfind(HTTP.build_headers([]), "User-Agent", 0)

      assert user_agent == "Braintree Elixir/#{Application.spec(:braintree, :vsn)}"
    end

    test "building an auth header from application config" do
      {_, auth_header} = List.keyfind(HTTP.build_headers([]), "Authorization", 0)

      assert auth_header == "Basic " <> Base.encode64("test:test")
    end

    test "building an auth header from only an access token" do
      headers = HTTP.build_headers(access_token: "special_access_token")
      {_, auth_header} = List.keyfind(headers, "Authorization", 0)

      assert auth_header == "Bearer special_access_token"
    end

    test "building an auth header from provided options" do
      headers =
        HTTP.build_headers(
          access_token: nil,
          private_key: "dynamic_key",
          public_key: "dyn_pub_key"
        )

      {_, auth_header} = List.keyfind(headers, "Authorization", 0)

      assert auth_header == "Basic ZHluX3B1Yl9rZXk6ZHluYW1pY19rZXk="
    end
  end

  describe "code_to_reason/1" do
    test "supports common HTTP statuses" do
      for {status, reason} <- [
            {400, :bad_request},
            {401, :unauthorized},
            {403, :forbidden},
            {404, :not_found},
            {406, :not_acceptable},
            {422, :unprocessable_entity},
            {426, :upgrade_required},
            {429, :too_many_requests},
            {500, :server_error},
            {501, :not_implemented},
            {502, :bad_gateway},
            {503, :service_unavailable},
            {504, :gateway_timeout}
          ] do
        assert HTTP.code_to_reason(status) == reason
      end
    end
  end

  defp compress(string), do: :zlib.gzip(string)
end
