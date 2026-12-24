defmodule Braintree.Testing.CreditCardNumbers do
  @moduledoc """
  The functions contained in this module provide credit card numbers that
  should be used when working in the sandbox environment. The sandbox will not
  accept any credit card numbers other than the ones listed below.

  For additional reference see:
  https://developers.braintreepayments.com/reference/general/testing/ruby
  """

  @spec all() :: [String.t()]
  def all do
    am_exes() ++
      carte_blanches() ++
      diners_clubs() ++ discovers() ++ jcbs() ++ master_cards() ++ unknowns() ++ visas()
  end

  @spec am_exes() :: [String.t()]
  def am_exes do
    ~w(378282246310005 371449635398431 378734493671000)
  end

  @spec carte_blanches() :: [String.t()]
  def carte_blanches do
    ~w(30569309025904)
  end

  @spec diners_clubs() :: [String.t()]
  def diners_clubs do
    ~w(38520000023237)
  end

  @spec discovers() :: [String.t()]
  def discovers do
    ~w(6011111111111117 6011000990139424)
  end

  @spec jcbs() :: [String.t()]
  def jcbs do
    ~w(3530111333300000 3566002020360505)
  end

  @spec master_cards() :: [String.t()]
  def master_cards do
    ~w(5105105105105100 5555555555554444)
  end

  @spec unknowns() :: [String.t()]
  def unknowns do
    ~w(1000000000000008)
  end

  @spec visas() :: [String.t()]
  def visas do
    ~w(4009348888881881 4012888888881881 4111111111111111 4000111111111115 4500600000000061)
  end

  defmodule FailsSandboxVerification do
    @moduledoc """
    These are vendor specific numbers that will always fail verification.
    """

    @spec all() :: [String.t()]
    def all do
      [am_ex(), discover(), master_card(), visa()]
    end

    @spec am_ex() :: String.t()
    def am_ex do
      "378734493671000"
    end

    @spec discover() :: String.t()
    def discover do
      "6011000990139424"
    end

    @spec master_card() :: String.t()
    def master_card do
      "5105105105105100"
    end

    @spec visa() :: String.t()
    def visa do
      "4000111111111115"
    end
  end
end
