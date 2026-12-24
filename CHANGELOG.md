# Changelog for Braintree v1.0

After ten years of production use, Braintree is finally v1.0! This release replaces hackney with
Req, makes responses consistent across every module, and removes options and fields that no longer
serve a purpose.

There are a few breaking changes, all of which are covered below.

## 🌐 Requests with Req

All requests are made with [Req][req] rather than hackney. The `http_options` config now accepts
any Req option, and the older timeout names are gone:

```diff
 config :braintree,
   http_options: [
-    recv_timeout: 15_000,
-    connect_timeout: 5_000
+    receive_timeout: 15_000,
+    connect_options: [timeout: 5_000]
   ]
```

Any other hackney options must be converted to their Req equivalent. Automatic retries and
redirects are disabled by default, because repeating a request may repeat a payment.

Switching to Req also makes it possible to stub responses with `Req.Test`, without a sandbox
account or a local server. See the [testing guide][tst] to get started.

[req]: https://hexdocs.pm/req
[tst]: testing.html

## 🧭 Consistent Responses

Searches that don't match anything return an empty list, because an empty result isn't a failure:

```diff
 case Braintree.Customer.search(params) do
-  {:error, :not_found} -> create_customer(params)
+  {:ok, []} -> create_customer(params)
   {:ok, [customer | _]} -> customer
 end
```

Nested values always have atom keys. Previously, maps within a list, such as a customer's
`addresses`, a transaction's `status_history`, or validation errors, had string keys instead:

```diff
-Enum.map(customer.addresses, & &1["region"])
+Enum.map(customer.addresses, & &1.region)
```

Watch out for this one while upgrading, as accessing the old string keys returns `nil` rather than
raising an error.

Finally, some fields were renamed to match Braintree's responses. The old names were never
populated, so they always had a default value:

| Struct                     | Old name               | New name               |
| -------------------------- | ---------------------- | ---------------------- |
| `Braintree.AddOn`          | `never_expires?`       | `never_expires`        |
| `Braintree.Discount`       | `never_expires?`       | `never_expires`        |
| `Braintree.PaypalAccount`  | `is_channel_initated`  | `is_channel_initiated` |
| `Braintree.Transaction`    | `subscription_details` | `subscription`         |

## v1.0.0 — 2026-12-24

### Changes

- [Braintree] Require Elixir 1.17 or later

- [Braintree] Remove support for Coinbase

  Braintree no longer supports Coinbase. This removes `coinbase_accounts` from customers,
  `coinbase_details` from transactions, and the `coinbase` testing nonce.

- [AddOn] Rename `never_expires?` to `never_expires`

  The field didn't match Braintree's response and was always `false`. The same change applies to
  `Discount`.

- [HTTP] Replace hackney with Req

  The `http_options` config accepts Req options rather than hackney options, and the
  `recv_timeout` and `connect_timeout` options are replaced by `receive_timeout` and
  `connect_options: [timeout: _]`.

- [HTTP] Return `:gateway_timeout` for 504 responses

  The previous reason, `:connect_timeout`, implied that a connection was never made.

- [HTTP] Flatten metadata for telemetry exception events

  The `kind`, `reason`, and `stacktrace` are now directly in the metadata for
  `[:braintree, :request, :exception]` events, rather than nested within `error`. That matches the
  events emitted by `:telemetry.span/3`.

- [PaypalAccount] Rename `is_channel_initated` to `is_channel_initiated`

  The misspelled field never matched Braintree's response and was always `false`.

- [Search] Return an empty list when nothing matches

  Searching for customers, subscriptions, or credit card verifications returns `{:ok, []}` rather
  than `{:error, :not_found}`.

- [SettlementBatchSummary] Add `custom_field` to records

  The value used for grouping is now in the `custom_field` field, rather than an undeclared key
  named after the custom field.

- [Transaction] Rename `subscription_details` to `subscription`

  The field didn't match Braintree's response and was always empty.

### Enhancements

- [Braintree] Accept consistent input when building structs

  All resource structs can be built with `new/1` from a flat map, a map wrapped in the resource's
  name, or a list of either. Previously some raised an error for flat maps, while others ignored
  wrapped values and returned an empty struct.

- [Braintree] Correct and standardize typespecs

  Return types and struct fields now match what functions actually return. Fields that may be `nil`
  are marked as such, which may surface new dialyzer warnings in applications.

- [Braintree] Reorganize documentation and output markdown

  Modules are grouped by purpose, there are standalone guides for searching, telemetry, and testing,
  and pages are available as markdown along with an `llms.txt` index.

- [HTTP] Accept `http_options` and `sandbox_endpoint` for individual calls

  Both options may be passed to any function that makes a request, just like other config.

- [HTTP] Report the library version in the user agent

### Bug Fixes

- [Braintree] Use atom keys for maps nested within lists

  Only maps nested directly within other maps were converted, which left string keys in lists such
  as `addresses`, `status_history`, and validation errors.

- [HTTP] Return errors for unexpected and unreadable responses

  Unknown statuses raised an error, and a response that couldn't be decoded appeared to be
  successful. Now unknown statuses return `{:error, :unexpected_status}`, and undecodable
  responses return `{:error, :invalid_response}`.

- [HTTP] Encode invalid characters in request paths

- [HTTP] Decode responses that aren't compressed

- [PaymentMethod] Return a struct for unknown payment method types

  Any type without a dedicated struct, such as a SEPA debit account, raised an error even though
  the request succeeded. Now they're returned as a `Braintree.UnknownPaymentMethod`, with the
  `type`, `token`, and all of the original `details`.

- [Search] Return an error when fetching a page of results fails

- [XML] Decode nested elements with a single child

  Compact XML with exactly one nested element was decoded as a raw tuple rather than a map.
  Braintree's indented responses weren't affected, but handwritten test stubs could be.
