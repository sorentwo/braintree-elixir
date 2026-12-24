# Telemetry

The library emits [telemetry][tel] events for each request.

[tel]: https://hexdocs.pm/telemetry

Immediately before the HTTP request is fired, a start event will be fired with the following shape:

```
 event name:    [:braintree, :request, :start]
 measurements:  %{system_time: System.system_time()}
 meta data:     %{method: method, path: path}
```

Once the HTTP call completes, a stop event will be fired with the following shape:

```
 event name:    [:braintree, :request, :stop]
 measurements:  %{duration: duration}
 meta data:     %{method: method, path: path, http_status: status}
```

If the HTTP client returns an error, an error event will be fired with the following shape:

```
 event name:    [:braintree, :request, :error]
 measurements:  %{duration: duration}
 meta data:     %{method: method, path: path, error: error_reason}
```

If an exception is raised during the HTTP call, an exception event will be fired with the following shape:

```
 event name:    [:braintree, :request, :exception]
 measurements:  %{duration: duration}
 meta data:     %{method: method, path: path, error: %{kind: kind, reason: reason, stacktrace: stacktrace}}
```
