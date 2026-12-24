defmodule Braintree.Construction do
  @moduledoc false

  import Braintree.Util, only: [atomize: 1]

  defmacro __using__(opts) do
    wrapper = Keyword.get(opts, :wrapper)

    quote do
      alias Braintree.Construction

      def new(params) when is_map(params) or is_list(params) do
        Construction.new(__MODULE__, params, unquote(wrapper))
      end

      defoverridable new: 1
    end
  end

  # Responses for a single resource are wrapped in the resource's name, while resources within a
  # list or another resource aren't. Either form is accepted when there's a wrapper.
  @spec new(module(), [map()], String.t() | nil) :: [struct()]
  @spec new(module(), map(), String.t() | nil) :: struct()
  def new(module, params, wrapper) when is_list(params) do
    Enum.map(params, &new(module, &1, wrapper))
  end

  def new(module, params, wrapper) when is_map(params) do
    params =
      case params do
        %{^wrapper => wrapped} when is_map(wrapped) -> wrapped
        _ -> params
      end

    struct(module, atomize(params))
  end
end
