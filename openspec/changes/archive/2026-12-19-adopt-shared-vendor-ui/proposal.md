# Closest Vendor 1.15.0

## Why

Sell routes currently start on a click, before a player can compare merchants. Names alone can hide the service a vendor offers. The settings, tracker and report use separate display code.

## What Changes

- Adopt LibThatThat 1.0.14 in the existing surfaces in #104. Keep character settings, Blizzard entry points, routing and purchase authority in Closest Vendor.
- Add a per-character Sound channel selector shared by Sound and Notifications. Preserve implicit client routing until an explicit choice. Route built-in and pack sounds through the same choice.
- Show known NPC roles in seller choices (#123). Use localized data when available. Keep unknown titles absent and never derive specialties from repair flags.
- Require a separate waypoint action after selection. Keep rank, distance, zone, default and NPC identity.
- Keep the transaction changes in #115 and the new help and report behavior in #120 and #121 separate.

## Capabilities

### Modified Capabilities

- seller-choice
- shared-presentation
- settings-interaction
- status-window
- notification-presentation
- craft-reminders
- diagnostics

## Impact

Both client packages, the character settings shell, navigation choices, notifications, reporting, tests and documentation. Add one optional character setting for the selected sound channel. No migration required. Review the interactive example before modifying any addon code.
