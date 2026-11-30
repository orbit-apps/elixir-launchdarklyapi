## Unreleased

## 0.4.0

- Send `LD-API-Version: 20240415` on every request, ahead of LaunchDarkly making it mandatory on January 1, 2027
- `LaunchDarklyAPI.FeatureFlags.list/1` follows pagination and returns every flag in `"items"`

## 0.3.0

- Migrate away from deprecated Users api
- BREAKING: removal of LaunchDarklyAPI.UserSettings and LaunchDarklyAPI.Users modules
- BREAKING: fixes a typo in a FeatureFlag.UserFlag struct key
- New: LaunchDarklyAPI.ContextSettings module

## 0.2.3

- Bump elixir, erlang, and all deps

## 0.2.0

- WARNING: moved to using Tesla, shouldn't break anything but the HTTP client is changing here.
