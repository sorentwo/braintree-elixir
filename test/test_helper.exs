# All requests are stubbed, but these values are still needed to build urls and headers.
for key <- [:merchant_id, :public_key, :private_key] do
  Braintree.put_env(key, "test")
end

ExUnit.start()
