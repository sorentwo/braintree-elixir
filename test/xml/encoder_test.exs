defmodule Braintree.XML.EncoderTest do
  use ExUnit.Case, async: true

  doctest Braintree.XML.Encoder

  import Braintree.XML.Encoder, only: [dump: 1]

  @xml_tag ~s|<?xml version="1.0" encoding="UTF-8" ?>|

  describe "dump/1" do
    test "with content" do
      assert_xml(%{first_name: "Parker", company: "Soren"}, """
      <company>Soren</company>
      <first-name>Parker</first-name>
      """)
    end

    test "with a nested map" do
      assert_xml(%{company: "Soren", nested: %{name: "Parker"}}, """
      <company>Soren</company>
      <nested>
      <name>Parker</name>
      </nested>
      """)
    end

    test "with a list of maps" do
      assert_xml(%{company: "Soren", nested: [%{name: "Parker"}, %{name: "Shannon"}]}, """
      <company>Soren</company>
      <nested type="array">
      <item>
      <name>Parker</name>
      </item>
      <item>
      <name>Shannon</name>
      </item>
      </nested>
      """)
    end

    test "with a list of values" do
      assert_xml(%{company: "Soren", pets: ["cat", "dog"]}, """
      <company>Soren</company>
      <pets type="array">
      <item>
      cat
      </item>
      <item>
      dog
      </item>
      </pets>
      """)
    end
  end

  defp assert_xml(params, expected) do
    assert dump(params) == @xml_tag <> "\n" <> String.trim_trailing(expected)
  end
end
