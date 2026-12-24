defmodule Braintree.ClientTokenTest do
  use ExUnit.Case, async: true

  alias Braintree.{ClientToken, ErrorResponse}

  @error_gzip :zlib.gzip("""
              <?xml version="1.0" encoding="UTF-8"?>
              <api-error-response>
                <message>Test Error.</message>
              </api-error-response>
              """)

  describe "generate/1" do
    test "returns an ErrorResponse when the API responds with 422" do
      Req.Test.stub(Braintree.HTTP, &Plug.Conn.send_resp(&1, 422, @error_gzip))

      assert {:error, %ErrorResponse{message: "Test Error."}} = ClientToken.generate()
    end

    test "returns an error tuple with a code when the response is not 200 or 422" do
      Req.Test.stub(Braintree.HTTP, &Plug.Conn.send_resp(&1, 500, "Something went wrong"))

      assert {:error, :server_error} = ClientToken.generate()
    end

    test "returns an error tuple with a code when the connection fails" do
      Req.Test.stub(Braintree.HTTP, &Req.Test.transport_error(&1, :econnrefused))

      assert {:error, :econnrefused} = ClientToken.generate()
    end
  end
end
