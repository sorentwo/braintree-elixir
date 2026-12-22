# Avoid running integration tests without the necessary configuration. This
# prevents running integration tests on CI, where the encrypted values may not
# be available.
if Braintree.get_env(:merchant_id) in [nil, ""] do
  IO.puts("Missing configuration, skipping integration tests")

  ExUnit.configure(exclude: [:integration])

  # Unit tests use a local server, but they still need values to build urls and headers.
  for key <- [:merchant_id, :public_key, :private_key] do
    Braintree.put_env(key, "test")
  end
end

ExUnit.start()
