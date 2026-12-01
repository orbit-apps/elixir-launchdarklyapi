# LaunchDarklyAPI

Launch Darkly API library.

WARNING: Not complete.

## Installation

```elixir
def deps do
  [
    {:launch_darkly_api, github: "orbit-apps/elixir-launchdarklyapi", tag: "v0.4.0"}
  ]
end
```

## Configuration

Add the following to your `config/prod.exs`

```elixir
config :launch_darkly_api, :authorization,
  access_token: System.get_env("LAUNCH_DARKLY_API_KEY")

config :launch_darkly_api, :environment, "production"
```

## Requests

- Every request sends `LD-API-Version: 20240415`, so behaviour doesn't depend on
  the API version the access token defaults to.
- Requests time out after 5 seconds. Context flag-setting writes on this API
  version regularly take over a second, and LaunchDarkly still applies a write
  whose response arrives after the client has given up, so an `{:error, :timeout}`
  from a write doesn't mean the change was lost.
- `LaunchDarklyAPI.FeatureFlags.list/1` pages through every flag in the project
  (100 per request) and returns them all in `"items"`.
