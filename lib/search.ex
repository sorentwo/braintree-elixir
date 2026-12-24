defmodule Braintree.Search do
  @moduledoc """
  Perform advanced searches on a resource.

  For additional reference see:
  https://developers.braintreepayments.com/reference/general/searching/search-fields/ruby
  """

  alias Braintree.HTTP

  @doc """
  Perform an advanced search on a resource, using the initializer to convert the results
  into structs.

  Returns `{:error, :not_found}` when nothing matches.

  ## Example

      search_params = %{first_name: %{is: "Jenna"}}

      {:ok, customers} =
        Braintree.Search.perform(search_params, "customers", &Braintree.Customer.new/1)
  """
  @spec perform(map(), String.t(), ([map()] -> [result]), Keyword.t()) ::
          {:ok, [result]} | HTTP.error()
        when result: term()
  def perform(params, resource, initializer, opts \\ []) when is_map(params) do
    with {:ok, payload} <- HTTP.post(resource <> "/advanced_search_ids", %{search: params}, opts) do
      fetch_all_records(payload, resource, initializer, opts)
    end
  end

  defp fetch_all_records(%{"search_results" => %{"ids" => []}}, _resource, _initializer, _opts) do
    {:error, :not_found}
  end

  defp fetch_all_records(
         %{"search_results" => %{"page_size" => page_size, "ids" => ids}},
         resource,
         initializer,
         opts
       ) do
    ids
    |> Enum.chunk_every(page_size)
    |> Enum.reduce_while({:ok, []}, fn ids_chunk, {:ok, pages} ->
      case fetch_records_chunk(ids_chunk, resource, initializer, opts) do
        {:ok, records} -> {:cont, {:ok, [records | pages]}}
        {:error, _reason} = error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, pages} -> {:ok, pages |> Enum.reverse() |> Enum.concat()}
      error -> error
    end
  end

  defp fetch_records_chunk(ids, resource, initializer, opts) do
    search_params = %{search: %{ids: ids}}

    with {:ok, payload} <- HTTP.post(resource <> "/advanced_search", search_params, opts) do
      {:ok, payload |> Map.fetch!(response_key(resource)) |> initializer.()}
    end
  end

  # Credit card verifications and transactions are an odd case because path to endpoints is
  # different from the object name in the XML.
  defp response_key(resource) when resource in ~w(verifications transactions) do
    "credit_card_#{resource}"
  end

  defp response_key(resource), do: resource
end
