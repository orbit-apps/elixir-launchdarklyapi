defmodule LaunchDarklyAPI.FeatureFlagsTest do
  use ExUnit.Case, async: true

  alias LaunchDarklyAPI.FeatureFlags
  alias Tesla.Mock

  defp flags(range), do: Enum.map(range, &%{"key" => "flag-#{&1}"})

  defp page(env, all_flags) do
    %{"limit" => limit, "offset" => offset} = URI.decode_query(URI.parse(env.url).query)
    items = Enum.slice(all_flags, String.to_integer(offset), String.to_integer(limit))
    %Tesla.Env{status: 200, body: %{"items" => items, "totalCount" => length(all_flags)}}
  end

  test "sends the pinned API version" do
    Mock.mock(fn env ->
      assert {"ld-api-version", "20240415"} in env.headers
      page(env, flags(1..3))
    end)

    assert {:ok, _} = FeatureFlags.list("proj")
  end

  test "list/1 follows pagination and returns every flag" do
    all_flags = flags(1..250)
    Mock.mock(&page(&1, all_flags))

    assert {:ok, %{"items" => items, "totalCount" => 250}} = FeatureFlags.list("proj")
    assert items == all_flags
  end

  test "list/1 handles a project with no flags" do
    Mock.mock(&page(&1, []))

    assert {:ok, %{"items" => []}} = FeatureFlags.list("proj")
  end

  test "list/1 returns the error from a failed page" do
    Mock.mock(fn env ->
      case URI.decode_query(URI.parse(env.url).query) do
        %{"offset" => "0"} -> page(env, flags(1..150))
        _ -> %Tesla.Env{status: 429, body: %{"message" => "rate limited"}}
      end
    end)

    assert {:error, %Tesla.Env{status: 429}} = FeatureFlags.list("proj")
  end
end
