# Testing

Requests are made with [Req][req], so you can use [`Req.Test`][rqt] to stub responses in your own
application's tests, without a sandbox account or a local server. Route requests to a stub in your
`test.exs`:

```elixir
config :braintree, http_options: [plug: {Req.Test, MyApp.Braintree}]
```

Then define the XML response within a test:

```elixir
test "finding a customer" do
  Req.Test.stub(MyApp.Braintree, fn conn ->
    xml = "<customer><id>123</id><company>Soren</company></customer>"

    Plug.Conn.send_resp(conn, 200, xml)
  end)

  assert {:ok, %{company: "Soren"}} = Braintree.Customer.find("123")
end
```

Stubs belong to the test process, so they're safe to use in `async` tests. Use
`Req.Test.transport_error/2` to simulate failures such as timeouts.

To use a local server instead, point the sandbox endpoint at it:

```elixir
config :braintree, :sandbox_endpoint, "http://localhost:4001/"
```

[req]: https://hexdocs.pm/req
[rqt]: https://hexdocs.pm/req/Req.Test.html
