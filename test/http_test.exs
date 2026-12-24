defmodule Braintree.HTTPTest do
  use ExUnit.Case

  import Braintree.Test.Support.{ConfigHelper, ServerHelper}
  import ExUnit.CaptureLog

  alias Braintree.{ConfigError, HTTP}

  defmodule Handler do
    def attach do
      :telemetry.attach_many(
        "braintree-testing",
        [
          [:braintree, :request, :start],
          [:braintree, :request, :stop],
          [:braintree, :request, :error]
        ],
        &__MODULE__.echo_event/4,
        %{caller: self()}
      )
    end

    def echo_event(event, measurements, metadata, config) do
      send(config.caller, {:event, event, measurements, metadata})
    end
  end

  test "build_url/2 builds a url from application config without options" do
    with_applicaton_config(:merchant_id, "qwertyid", fn ->
      assert HTTP.build_url("customer", []) =~
               "sandbox.braintreegateway.com/merchants/qwertyid/customer"
    end)
  end

  test "build_url/2 builds a url from provided options" do
    assert HTTP.build_url("customer", environment: "production", merchant_id: "opts_merchant_id") =~
             "api.braintreegateway.com/merchants/opts_merchant_id/customer"
  end

  test "build_url/2 raises a helpful error message without config" do
    assert_config_error(:merchant_id, fn ->
      HTTP.build_url("customer", [])
    end)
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

    assert HTTP.decode_body(xml) == %{"company" => %{"name" => "Soren"}}
  end

  test "decode_body/1 safely handles empty responses" do
    assert HTTP.decode_body(compress("")) == %{}
    assert HTTP.decode_body(compress(" ")) == %{}
  end

  test "decode_body/1 logs unhandled errors" do
    assert capture_log(fn ->
             HTTP.decode_body("asdf")
           end) =~ "unprocessable response"
  end

  test "build_options/1 sets default options" do
    options = HTTP.build_options([])

    assert options[:receive_timeout] == 30_000
    assert options[:connect_options][:timeout] == 10_000
    assert options[:retry] == false
    assert options[:redirect] == false
  end

  test "build_options/1 allows overriding timeout defaults via config" do
    http_options = [receive_timeout: 15_000, connect_options: [timeout: 5_000]]

    with_applicaton_config(:http_options, http_options, fn ->
      options = HTTP.build_options([])

      assert options[:receive_timeout] == 15_000
      assert options[:connect_options][:timeout] == 5_000
    end)
  end

  test "build_options/1 supports the legacy timeout names" do
    with_applicaton_config(:http_options, [recv_timeout: 15_000, connect_timeout: 5_000], fn ->
      options = HTTP.build_options([])

      assert options[:receive_timeout] == 15_000
      assert options[:connect_options][:timeout] == 5_000
      refute Keyword.has_key?(options, :recv_timeout)
      refute Keyword.has_key?(options, :connect_timeout)
    end)
  end

  test "build_options/1 merges custom options with defaults" do
    http_options = [custom_option: :value, connect_options: [transport_opts: [inet6: true]]]

    with_applicaton_config(:http_options, http_options, fn ->
      options = HTTP.build_options(url: "https://api.braintreegateway.com/merchants/123foo/")

      assert options[:custom_option] == :value
      assert options[:receive_timeout] == 30_000
      assert options[:connect_options][:timeout] == 10_000

      assert %{inet6: true, cacertfile: _, verify: :verify_peer} =
               Map.new(options[:connect_options][:transport_opts])
    end)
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
      port = start_server(&Plug.Conn.send_resp(&1, 401, ""))

      with_applicaton_config(:sandbox_endpoint, "localhost:#{port}/", fn ->
        assert {:error, :unauthorized} = HTTP.request(:get, "customers")
      end)
    end
  end

  describe "request/4 against a local server" do
    setup do
      {:ok, opts: [merchant_id: "merchant", public_key: "pub", private_key: "key"]}
    end

    test "encodes invalid path characters", %{opts: opts} do
      caller = self()

      port =
        start_server(fn conn ->
          send(caller, {:path, conn.request_path})
          Plug.Conn.send_resp(conn, 200, compress(""))
        end)

      with_applicaton_config(:sandbox_endpoint, "localhost:#{port}/", fn ->
        for {path, expected} <- [{"a b", "a%20b"}, {"é", "%C3%A9"}, {"a%20b", "a%20b"}] do
          assert {:ok, _} = HTTP.request(:get, "customers/#{path}", %{}, opts)

          expected = "/merchant/customers/#{expected}"
          assert_receive {:path, ^expected}
        end
      end)
    end

    test "never retries or follows redirects", %{opts: opts} do
      caller = self()

      port =
        start_server(fn conn ->
          send(caller, {:request, conn.method, conn.request_path})

          conn
          |> Plug.Conn.put_resp_header("location", "/elsewhere")
          |> Plug.Conn.send_resp(String.to_integer(Path.basename(conn.request_path)), "")
        end)

      with_applicaton_config(:sandbox_endpoint, "http://localhost:#{port}/", fn ->
        for {status, expected} <- [{302, {:ok, ""}}, {503, {:error, :service_unavailable}}] do
          assert expected == HTTP.request(:get, "status/#{status}", %{}, opts)

          path = "/merchant/status/#{status}"
          assert_received {:request, "GET", ^path}
          refute_received {:request, _, _}
        end
      end)
    end
  end

  describe "telemetry events from request" do
    setup do
      on_exit(fn -> :telemetry.detach("braintree-testing") end)
    end

    test "emits a start and stop message on a successful request" do
      Enum.each([200, 422, 500], fn code ->
        path = "foo#{code}"

        body =
          case code do
            200 ->
              ~s|<?xml version="1.0" encoding="UTF-8" ?>\n<company><name>Soren</name></company>|

            _ ->
              ~s|<?xml version="1.0" encoding="UTF-8" ?>\n<api_error_response><message>Test Error</message></api_error_response>|
          end

        request_path = "/junkmerchantid/#{path}"

        port =
          start_server(fn %{method: "POST", request_path: ^request_path} = conn ->
            Plug.Conn.send_resp(conn, code, compress(body))
          end)

        with_applicaton_config(:sandbox_endpoint, "localhost:#{port}/", fn ->
          with_applicaton_config(:merchant_id, "junkmerchantid", fn ->
            Handler.attach()

            HTTP.request(:post, path, %{})

            assert_receive {:event, [:braintree, :request, :start], %{system_time: _},
                            %{method: :post, path: _}}

            assert_receive {:event, [:braintree, :request, :stop], %{duration: _},
                            %{method: :post, path: _, http_status: ^code}}
          end)
        end)
      end)
    end

    test "emits an error event on exception" do
      with_applicaton_config(:sandbox_endpoint, "localhost:#{closed_port()}/", fn ->
        with_applicaton_config(:merchant_id, "junkmerchantid", fn ->
          Handler.attach()

          HTTP.request(:post, "/junkmerchant/foo", %{})

          assert_receive {:event, [:braintree, :request, :start], %{system_time: _},
                          %{method: :post, path: "/junkmerchant/foo"}}

          assert_receive {:event, [:braintree, :request, :error], %{duration: _},
                          %{method: :post, path: "/junkmerchant/foo", error: :econnrefused}}
        end)
      end)
    end
  end

  describe "build_headers/1" do
    test "building an auth header from application config" do
      with_applicaton_config(:private_key, "the_private_key", fn ->
        with_applicaton_config(:public_key, "the_public_key", fn ->
          {_, auth_header} = List.keyfind(HTTP.build_headers([]), "Authorization", 0)

          assert auth_header == "Basic dGhlX3B1YmxpY19rZXk6dGhlX3ByaXZhdGVfa2V5"
        end)
      end)
    end

    test "building an auth header from only an access token" do
      with_applicaton_config(:access_token, "special_access_token", fn ->
        {_, auth_header} = List.keyfind(HTTP.build_headers([]), "Authorization", 0)

        assert auth_header == "Bearer special_access_token"
      end)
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

    test "build_headers/1 raises a helpful error message without config" do
      assert_config_error(:public_key, fn ->
        HTTP.build_headers([])
      end)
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
            {504, :connect_timeout}
          ] do
        assert HTTP.code_to_reason(status) == reason
      end
    end
  end

  defp compress(string), do: :zlib.gzip(string)

  defp assert_config_error(key, fun) do
    value = Braintree.get_env(key)

    try do
      Application.delete_env(:braintree, key)
      assert_raise ConfigError, "missing config for :#{key}", fun
    after
      Braintree.put_env(key, value)
    end
  end
end
