# Braintree

[![Build Status](https://github.com/sorentwo/braintree-elixir/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/sorentwo/braintree-elixir/actions/workflows/ci.yml)
[![Hex version](https://img.shields.io/hexpm/v/braintree.svg "Hex version")](https://hex.pm/packages/braintree)
[![Hex downloads](https://img.shields.io/hexpm/dt/braintree.svg "Hex downloads")](https://hex.pm/packages/braintree)
[![Inline docs](https://inch-ci.org/github/sorentwo/braintree-elixir.svg)](https://inch-ci.org/github/sorentwo/braintree-elixir)

A native [Braintree][braintree] client library for Elixir.

[braintree]: https://www.braintreepayments.com

## Installation

Add braintree to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [{:braintree, "~> 0.17"}]
end
```

Once that is configured you are all set. Braintree is a library, not an application, and HTTP
requests are made with [Req][req], which is started automatically.

[req]: https://hexdocs.pm/req

Within your application you will need to configure the merchant id and authorization keys. You do
*not* want to put this information in your `config.exs` file! Either put it in a
`{prod,dev,test}.secret.exs` file which is sourced by `config.exs`, or read the values in from the
environment in `runtime.exs`:

```elixir
config :braintree,
  environment: :sandbox,
  master_merchant_id: System.fetch_env!("BRAINTREE_MASTER_MERCHANT_ID"),
  merchant_id: System.fetch_env!("BRAINTREE_MERCHANT_ID"),
  public_key: System.fetch_env!("BRAINTREE_PUBLIC_KEY"),
  private_key: System.fetch_env!("BRAINTREE_PRIVATE_KEY")
```

Furthermore, the environment defaults to `:sandbox`, so you'll want to configure it with
`:production` in `prod.exs`.

Braintree has certificates that will be used for verification during the HTTP request. This
library includes them and will use them by default, but if you need to override them, you may
provide the configuration `:cacertfile` and `:sandbox_cacertfile`.

You may also pass any of these configuration keys as options to functions that perform an API
call, in which case they take precedence for that call:

```elixir
Braintree.Customer.find("customer_id", merchant_id: "other_merchant_id")
```

You can optionally configure HTTP request timeouts. The library sets reasonable defaults, but you
can override them with any [Req options][opts]:

```elixir
config :braintree, http_options: [receive_timeout: 30_000, connect_options: [timeout: 10_000]]
```

Available timeout options:

- `receive_timeout` - Maximum time to wait when receiving data from the server (default: 30,000ms)
- `connect_options: [timeout: _]` - Maximum time to wait when establishing a connection (default:
  10,000ms)

The older `recv_timeout` and `connect_timeout` names are still supported. Requests aren't retried
by default because repeating a request may repeat a payment.

[opts]: https://hexdocs.pm/req/Req.html#new/1

## Usage

The online [documentation][doc] for Ruby/Java/Python etc. will give you a general idea of the
modules and available functionality. Where possible the namespacing has been preserved.

The CRUD functions for each action module break down like this:

```elixir
alias Braintree.Customer
alias Braintree.ErrorResponse, as: Error

case Customer.create(%{company: "Whale Corp"}) do
  {:ok, %Customer{} = customer} -> do_stuff_with_customer(customer)
  {:error, %Error{} = error} -> do_stuff_with_error(error)
  {:error, reason} -> do_stuff_with_reason(reason)
end
```

Failed validations return an `ErrorResponse`, while other failures return a reason such as
`:not_found`, `:unauthorized`, or `:timeout`.

[doc]: https://developers.braintreepayments.com/

## Guides

- [Searching](guides/searching.md) - Construct queries to search for customers, verifications, and more
- [Telemetry](guides/telemetry.md) - Handle the events emitted for each request
- [Testing](guides/testing.md) - Stub responses in your application's tests

## Contributing

Run the tests with `mix test`. A Braintree account isn't needed, because the tests in
`test/integration` replay responses from `test/fixtures`. Most were recorded from the Braintree
sandbox, and those written by hand say so at the top.

Each test has its own fixture, named after the test, which lists the expected requests and their
responses in order:

```
>>> GET customers/123

<<< 200
<customer><id>123</id></customer>
```

## License

MIT License, see [LICENSE.txt](https://github.com/sorentwo/braintree-elixir/blob/main/LICENSE.txt) for details.
