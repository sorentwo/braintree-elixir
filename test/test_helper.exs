# Requests are stubbed by default, but these values are still needed to build urls and headers.
for key <- [:merchant_id, :public_key, :private_key] do
  Braintree.put_env(key, "test")
end

Braintree.put_env(:http_options, plug: {Req.Test, Braintree.HTTP})

ExUnit.start()
