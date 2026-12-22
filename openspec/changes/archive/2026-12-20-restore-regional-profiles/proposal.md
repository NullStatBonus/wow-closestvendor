## Why

Closest Vendor drops Profiles when the game returns no realm name. Players then see only Character below the title and lose the route to their saved settings. This affects #104.

## What Changes

Support regional names in the identity adapter. Keep Profiles in the sidebar and show a reason when edits would be unsafe.

## Capabilities

### Modified Capabilities

- `settings-interaction` — keep profile access and identify the active profile.
- `status-window` — show only the addon title and an unboxed settings cog during live tracking.

## Impact

Existing realm keys, account data, personal settings, test settings and LibThatThat 1.0.17 remain in use.
