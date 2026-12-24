defmodule Braintree.Test.Support.ServerHelper do
  @moduledoc false

  @behaviour Plug

  import ExUnit.Callbacks, only: [start_supervised!: 2]

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, %{handler: handler}), do: handler.(conn)

  def start_server(handler) do
    options = [
      plug: {__MODULE__, %{handler: handler}},
      ip: :loopback,
      port: 0,
      startup_log: false
    ]

    server = start_supervised!({Bandit, options}, id: make_ref())
    {:ok, {_address, port}} = ThousandIsland.listener_info(server)

    port
  end

  def closed_port do
    {:ok, socket} = :gen_tcp.listen(0, ip: :loopback)
    {:ok, port} = :inet.port(socket)
    :ok = :gen_tcp.close(socket)

    port
  end
end
