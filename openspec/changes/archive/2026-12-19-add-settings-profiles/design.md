## Context

Use KeepThat as the reference. Its Options.Profiles wraps the LTT ProfileOptions group and Options.SwitchScope opens NewConfirmation. Its database uses Default for new characters. Closest Vendor currently stores a character configuration and keeps long-lived table references. Changing just the selection would leave old settings active.

## Storage and route audit

Both TOCs save ClosestVendorDB per account and ClosestVendorCharDB per character. Core.swapTestSettings keeps cfg, hud and toast references live and temporarily saves personal values in realSettings. Profile selection must preserve these references and never commit temporary values. Preserve active routes, learned data, log state and pending safety checks. Options.Open owns the window, Options.SUBPAGES supplies the Blizzard launchers, and Presentation.PAGES validates command destinations. All twelve current pages use LTT renderers.

## Goals

Add one Profiles category between Advanced and About, including the compact picker, with the same controls and confirmation flow as KeepThat. No change to vendor matching, transactions or waypoint ownership.

## Decisions

- Pin LTT v1.0.16 at `617f688f80f56a14695883863dc699a361852948` with runtime SHA-256 `d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43`. Regenerate metadata. Insert NewProfilesPage({read,apply}) unchanged once into the settings window. Use the same descriptor for all entry points. No custom rows or Ace fallback. Keep other pages available with an older provider.
- Use the existing account store for profile data. Read a fresh snapshot without writing. Lock during tests and invalidate stale requests when context changes. Recheck owner, active key, source, destination, permissions and usage at apply time. LTT owns confirmations. Apply one raw operation per approval. Scope text reports the current profile on every page. Use the existing settings route for direct access.
- Isolate profile data from account discovery and character diagnostics. For existing saves, migrate current settings and window positions once to the character profile. Restore any stashed personal values before migration. Keep legacy values until a successful migration. Fresh characters use shared Default. Switching preserves both sides. New creates a profile from factory defaults. Copy From explicitly overwrites the active profile.
- Cancel move mode and pending edits on switch. Close stale confirmations. Refresh live references, rows and notification preferences together. Never let a pending merchant question authorize a purchase after a switch.
- Keep the test configuration temporary and unavailable in profile choices. Disable management while testing. Keep character diagnostics local and names out of shared reports. Handle missing dependencies with an explanation and no changes.

## Risks and checks

Avoid overwriting existing profiles, circular saved tables, aliases between copies or partial migration on reload. Test an upgrade, repeated login, two characters on the same shared profile, independent switches, reserved names, stale dialogs, failed loads and recovery.

## Package and provider audit

Both 1.16.0 manifests load Profiles.lua after Commands.lua. The local ZIP contains the same profile module, runtime, version metadata and LTT license. Loading the 1.0.15 and 1.0.16 runtimes in either order leaves minor 16 active. An older provider without NewProfilesPage leaves other settings available and returns an unavailable message for the Profiles command. No host-managed confirmation or Ace profile page is registered.

The offline tests cover an existing character, a fresh character, shared settings, pending changes, cancellation, test locks, idle input, saved values across reload and stale destinations. A player still needs to verify the native layout and keyboard focus.

## Review

The local interactive preview (`build/profiles-approved.html`) uses synthetic characters and tab-local state. SHA-256 `b4c7e4fbdd554ae47fdcd344fb8116e00db95b60bdbebb8db9d6bee531fd86c4`. Chromium checked 940, 580 and 340 px widths. Owner approved the shared six-row page. PR #125 records its scope and checksum. Native focus, persistence and rendering still need verification.
