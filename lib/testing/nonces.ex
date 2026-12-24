defmodule Braintree.Testing.Nonces do
  @moduledoc """
  A collection of static payment nonces provided to simplify testing server
  side code.

  Nonces are preferred over credit card numbers when testing payment methods.
  Only a subset of nonces are defined here. For the full list see the sandbox
  documentation about [payment method nonces][pmn].

  [pmn]: https://developers.braintreepayments.com/reference/general/testing/ruby#payment-method-nonces
  """

  @spec transactable() :: String.t()
  def transactable do
    "fake-valid-nonce"
  end

  @spec consumed() :: String.t()
  def consumed do
    "fake-consumed-nonce"
  end

  @spec paypal_future_payment() :: String.t()
  def paypal_future_payment do
    "fake-paypal-billing-agreement-nonce"
  end

  @spec android_pay_visa_nonce() :: String.t()
  def android_pay_visa_nonce do
    "fake-android-pay-visa-nonce"
  end

  @spec android_pay_mastercard_nonce() :: String.t()
  def android_pay_mastercard_nonce do
    "fake-android-pay-mastercard-nonce"
  end

  @spec android_pay_amex_nonce() :: String.t()
  def android_pay_amex_nonce do
    "fake-android-pay-amex-nonce"
  end

  @spec android_pay_discover_nonce() :: String.t()
  def android_pay_discover_nonce do
    "fake-android-pay-discover-nonce"
  end

  @spec apple_pay_visa() :: String.t()
  def apple_pay_visa do
    "fake-apple-pay-visa-nonce"
  end

  @spec apple_pay_master_card() :: String.t()
  def apple_pay_master_card do
    "fake-apple-pay-mastercard-nonce"
  end

  @spec apple_pay_am_ex() :: String.t()
  def apple_pay_am_ex do
    "fake-apple-pay-amex-nonce"
  end

  @spec abstract_transactable() :: String.t()
  def abstract_transactable do
    "fake-abstract-transactable-nonce"
  end

  @spec coinbase() :: String.t()
  def coinbase do
    "fake-coinbase-nonce"
  end

  @spec venmo_account() :: String.t()
  def venmo_account do
    "fake-venmo-account-nonce"
  end
end
