defmodule Braintree.HTTP do
  @moduledoc """
  Base client for all server interaction, used by all endpoint specific
  modules.

  This request wrapper coordinates the remote server, headers, authorization
  and SSL options.

  Using `Braintree.HTTP` requires the presence of three config values:

  * `merchant_id` - Braintree merchant id
  * `private_key` - Braintree private key
  * `public_key` - Braintree public key

  All three values must be set or a `Braintree.ConfigError` will be raised at
  runtime. The exception is when an `access_token` is configured, which is used
  in place of the `public_key` and `private_key`.

  Any of these may be `{:system, "VAR_NAME"}`, in which case the value is read
  from the system environment with `System.get_env("VAR_NAME")`.
  """

  require Logger

  alias Braintree.ErrorResponse, as: Error
  alias Braintree.XML.{Decoder, Encoder}

  @type error :: {:error, atom() | tuple() | Error.t()}

  @type response :: {:ok, map() | String.t()} | error()

  @production_endpoint "https://api.braintreegateway.com/"
  @cacertfile "/certs/api_braintreegateway_com.ca.crt"
  @sandbox_endpoint "https://api.sandbox.braintreegateway.com/"

  @headers [
    {"Accept", "application/xml"},
    {"User-Agent", "Braintree Elixir/0.1"},
    {"Accept-Encoding", "gzip"},
    {"X-ApiVersion", "4"},
    {"Content-Type", "application/xml"}
  ]

  @statuses %{
    400 => :bad_request,
    401 => :unauthorized,
    403 => :forbidden,
    404 => :not_found,
    406 => :not_acceptable,
    408 => :request_timeout,
    422 => :unprocessable_entity,
    426 => :upgrade_required,
    429 => :too_many_requests,
    500 => :server_error,
    501 => :not_implemented,
    502 => :bad_gateway,
    503 => :service_unavailable,
    504 => :connect_timeout
  }

  @doc ~S"""
  Make a request to the Braintree servers.

  All of the endpoint specific modules use this function, and it can be used
  directly to supplement missing functionality.

  ## Example

      defmodule MyApp.Disbursement do
        alias Braintree.HTTP

        def disburse(params \\ %{}) do
          HTTP.request(:get, "disbursements", params)
        end
      end
  """
  @spec request(atom(), String.t(), String.t() | map(), Keyword.t()) :: response()
  def request(method, path, body \\ %{}, opts \\ []) do
    emit_start(method, path)

    start_time = System.monotonic_time()

    try do
      url = build_url(path, opts)

      [{:url, url} | opts]
      |> build_options()
      |> Keyword.merge(
        method: method,
        url: encode_url(url),
        headers: build_headers(opts),
        body: encode_body(body)
      )
      |> Req.request()
    catch
      kind, reason ->
        duration = System.monotonic_time() - start_time

        emit_exception(duration, method, path, %{
          kind: kind,
          reason: reason,
          stacktrace: __STACKTRACE__
        })

        :erlang.raise(kind, reason, __STACKTRACE__)
    else
      {:ok, %{status: code, body: body}} when code in 200..299 ->
        duration = System.monotonic_time() - start_time
        emit_stop(duration, method, path, code)
        decode_body(body)

      {:ok, %{status: code}} when code in 300..399 ->
        duration = System.monotonic_time() - start_time
        emit_stop(duration, method, path, code)
        {:ok, ""}

      {:ok, %{status: 422, body: body}} ->
        duration = System.monotonic_time() - start_time
        emit_stop(duration, method, path, 422)

        {
          :error,
          body
          |> decode_body()
          |> resolve_error_response()
        }

      {:ok, %{status: code}} ->
        duration = System.monotonic_time() - start_time
        emit_stop(duration, method, path, code)
        {:error, code_to_reason(code)}

      {:error, %{reason: reason}} ->
        duration = System.monotonic_time() - start_time
        emit_error(duration, method, path, reason)
        {:error, reason}
    end
  end

  for method <- ~w(get delete post put)a do
    @doc "Make a `#{method}` request without a body or options. See `request/4`."
    @spec unquote(method)(String.t()) :: response()
    def unquote(method)(path) do
      request(unquote(method), path, %{}, [])
    end

    @doc "Make a `#{method}` request with either a body or options. See `request/4`."
    @spec unquote(method)(String.t(), map() | Keyword.t()) :: response()
    def unquote(method)(path, payload) when is_map(payload) do
      request(unquote(method), path, payload, [])
    end

    def unquote(method)(path, opts) when is_list(opts) do
      request(unquote(method), path, %{}, opts)
    end

    @doc "Make a `#{method}` request with a body and options. See `request/4`."
    @spec unquote(method)(String.t(), map(), Keyword.t()) :: response()
    def unquote(method)(path, payload, opts) do
      request(unquote(method), path, payload, opts)
    end
  end

  ## Helper Functions

  @doc false
  @spec build_url(String.t(), Keyword.t()) :: String.t()
  def build_url(path, opts) do
    environment = opts |> get_lazy_env(:environment) |> maybe_to_atom()
    merchant_id = get_lazy_env(opts, :merchant_id)

    Keyword.fetch!(endpoints(opts), environment) <> merchant_id <> "/" <> path
  end

  # Ids are interpolated into paths as is, and may contain characters that aren't valid in a url.
  # Anything that is already percent encoded is left alone.
  defp encode_url(url), do: URI.encode(url, &(&1 == ?% or URI.char_unescaped?(&1)))

  defp maybe_to_atom(value) when is_binary(value), do: String.to_existing_atom(value)
  defp maybe_to_atom(value) when is_atom(value), do: value

  @doc false
  @spec encode_body(String.t() | map()) :: String.t()
  def encode_body(body) when body == "" or body == %{}, do: ""
  def encode_body(body), do: Encoder.dump(body)

  @doc false
  @spec decode_body(binary()) :: {:ok, map()} | {:error, :invalid_response}
  def decode_body(body) do
    {:ok, body |> decompress() |> String.trim() |> Decoder.load()}
  catch
    # The xml parser exits when a document is malformed
    kind, _reason when kind in [:error, :exit] ->
      Logger.error("unprocessable response")

      {:error, :invalid_response}
  end

  defp decompress(<<0x1F, 0x8B, _rest::binary>> = body), do: :zlib.gunzip(body)
  defp decompress(body), do: body

  @doc false
  @spec build_headers(Keyword.t()) :: [{String.t(), String.t()}]
  def build_headers(opts) do
    auth_header =
      case get_lazy_env(opts, :access_token, :none) do
        token when is_binary(token) ->
          "Bearer " <> token

        _ ->
          username = get_lazy_env(opts, :public_key)
          password = get_lazy_env(opts, :private_key)

          "Basic " <> :base64.encode("#{username}:#{password}")
      end

    [{"Authorization", auth_header} | @headers]
  end

  defp get_lazy_env(opts, key, default \\ nil) do
    Keyword.get_lazy(opts, key, fn -> Braintree.get_env(key, default) end)
  end

  @doc false
  @spec build_options(Keyword.t()) :: Keyword.t()
  def build_options(opts) do
    # The hackney names for timeouts are still supported for backward compatibility
    {timeouts, http_options} =
      opts
      |> get_lazy_env(:http_options, [])
      |> Keyword.split([:recv_timeout, :connect_timeout])

    {connect_options, http_options} = Keyword.pop(http_options, :connect_options, [])

    connect_options =
      [timeout: Keyword.get(timeouts, :connect_timeout, 10_000), transport_opts: ssl_opts(opts)]
      |> Keyword.merge(connect_options, fn
        :transport_opts, default, custom -> Keyword.merge(default, custom)
        _key, _default, custom -> custom
      end)

    # Retrying is disabled because repeating a request may repeat a payment. Bodies are kept raw
    # because `decode_body/1` handles decompression.
    [receive_timeout: Keyword.get(timeouts, :recv_timeout, 30_000), redirect: false, retry: false]
    |> Keyword.merge(http_options)
    |> Keyword.merge(connect_options: connect_options, raw: true)
  end

  defp ssl_opts(opts) do
    case opts[:url] do
      @production_endpoint <> _ ->
        [verify: :verify_peer, cacertfile: cacertfile(opts, :cacertfile)]

      @sandbox_endpoint <> _ ->
        [verify: :verify_peer, cacertfile: cacertfile(opts, :sandbox_cacertfile)]

      _ ->
        []
    end
  end

  defp cacertfile(opts, key) do
    get_lazy_env(opts, key, fn -> Path.join(:code.priv_dir(:braintree), @cacertfile) end)
  end

  @doc false
  @spec code_to_reason(integer()) :: atom()
  def code_to_reason(integer)

  for {code, status} <- @statuses do
    def code_to_reason(unquote(code)), do: unquote(status)
  end

  def code_to_reason(_code), do: :unexpected_status

  defp resolve_error_response({:ok, %{"api_error_response" => api_error_response}}) do
    Error.new(api_error_response)
  end

  defp resolve_error_response(_response) do
    Error.new(%{message: "Unprocessable Entity"})
  end

  defp endpoints(opts) do
    [production: @production_endpoint <> "merchants/", sandbox: sandbox_endpoint(opts)]
  end

  defp sandbox_endpoint(opts) do
    endpoint = get_lazy_env(opts, :sandbox_endpoint, @sandbox_endpoint <> "merchants/")

    if endpoint =~ "://", do: endpoint, else: "http://" <> endpoint
  end

  defp emit_start(method, path) do
    :telemetry.execute(
      [:braintree, :request, :start],
      %{system_time: System.system_time()},
      %{method: method, path: path}
    )
  end

  defp emit_exception(duration, method, path, error_data) do
    :telemetry.execute(
      [:braintree, :request, :exception],
      %{duration: duration},
      %{method: method, path: path, error: error_data}
    )
  end

  defp emit_error(duration, method, path, error_reason) do
    :telemetry.execute(
      [:braintree, :request, :error],
      %{duration: duration},
      %{method: method, path: path, error: error_reason}
    )
  end

  defp emit_stop(duration, method, path, code) do
    :telemetry.execute(
      [:braintree, :request, :stop],
      %{duration: duration},
      %{method: method, path: path, http_status: code}
    )
  end
end
