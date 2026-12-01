defmodule LaunchDarklyAPI.FeatureFlags do
  alias LaunchDarklyAPI.REST

  # LaunchDarkly's maximum page size for listing flags
  @page_size 100

  @doc """
  Lists every flag in the project, following pagination. The result has the
  shape of a single page, with `"items"` holding the flags from all pages.
  """
  @spec list(String.t()) :: {:ok | :error, any()}
  def list(project_key), do: list_from(project_key, 0, [])

  def get(project_key, feature_key, params \\ %{}),
    do: REST.get("flags/#{project_key}/#{feature_key}?" <> URI.encode_query(params))

  defp list_from(project_key, offset, acc) do
    query = URI.encode_query(%{limit: @page_size, offset: offset})

    case REST.get("flags/#{project_key}?" <> query) do
      {:ok, %{"items" => items} = page} ->
        acc = acc ++ items
        # Advances by what was returned, since a page can hold fewer than @page_size items
        next_offset = offset + length(items)

        if items == [] or next_offset >= Map.get(page, "totalCount", 0),
          do: {:ok, Map.put(page, "items", acc)},
          else: list_from(project_key, next_offset, acc)

      other ->
        other
    end
  end
end
