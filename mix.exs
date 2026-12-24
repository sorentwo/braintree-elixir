defmodule Braintree.Mixfile do
  use Mix.Project

  @version "1.0.0"
  @source_url "https://github.com/sorentwo/braintree-elixir"

  def project do
    [
      app: :braintree,
      version: @version,
      elixir: "~> 1.17",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      description: description(),
      package: package(),
      name: "Braintree",
      deps: deps(),
      docs: docs(),
      dialyzer: [
        flags: [:unmatched_returns, :error_handling],
        plt_add_apps: [:ex_unit]
      ]
    ]
  end

  def application do
    [
      extra_applications: [:logger, :xmerl, :telemetry],
      env: [
        environment: :sandbox,
        master_merchant_id: {:system, "BRAINTREE_MASTER_MERCHANT_ID"},
        merchant_id: {:system, "BRAINTREE_MERCHANT_ID"},
        private_key: {:system, "BRAINTREE_PRIVATE_KEY"},
        public_key: {:system, "BRAINTREE_PUBLIC_KEY"}
      ]
    ]
  end

  defp description do
    """
    Native Braintree client library for Elixir
    """
  end

  defp package do
    [
      maintainers: ["Parker Selbert"],
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib priv mix.exs README.md CHANGELOG.md LICENSE.txt)
    ]
  end

  defp deps do
    [
      {:plug, "~> 1.20"},
      {:req, "~> 0.7"},
      {:telemetry, "~> 1.0"},
      {:ex_doc, "~> 0.40", only: [:dev, :test], runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:bandit, "~> 1.16", only: :test}
    ]
  end

  defp docs do
    [
      main: "readme",
      api_reference: false,
      extra_section: "Guides",
      source_ref: "v#{@version}",
      source_url: @source_url,
      formatters: ["html", "markdown"],
      extras: [
        "README.md",
        "guides/searching.md",
        "guides/telemetry.md",
        "guides/testing.md",
        "CHANGELOG.md": [title: "Changelog"]
      ],
      groups_for_modules: groups_for_modules(),
      skip_undefined_reference_warnings_on: ["CHANGELOG.md"]
    ]
  end

  defp groups_for_modules do
    [
      Customers: [
        Braintree.Address,
        Braintree.Customer
      ],
      "Payment Methods": [
        Braintree.AndroidPayCard,
        Braintree.ApplePayCard,
        Braintree.ClientToken,
        Braintree.CreditCard,
        Braintree.CreditCardVerification,
        Braintree.PaymentMethod,
        Braintree.PaymentMethodNonce,
        Braintree.PaypalAccount,
        Braintree.UnknownPaymentMethod,
        Braintree.UsBankAccount,
        Braintree.VenmoAccount
      ],
      Transactions: [
        Braintree.SettlementBatchSummary,
        Braintree.SettlementBatchSummary.Record,
        Braintree.Transaction,
        Braintree.TransactionLineItem
      ],
      "Recurring Billing": [
        Braintree.AddOn,
        Braintree.Discount,
        Braintree.Plan,
        Braintree.Subscription
      ],
      "Merchant Accounts": [~r/^Braintree\.Merchant\./],
      Requests: [
        Braintree.ErrorResponse,
        Braintree.HTTP,
        Braintree.Search
      ],
      Webhooks: [Braintree.Webhook],
      Testing: [~r/^Braintree\.Testing\./]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]
end
