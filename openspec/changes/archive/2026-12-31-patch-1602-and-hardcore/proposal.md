## Why

WoW Forever patch 1.60.2 can refuse the tracking of a map waypoint, and a Hardcore ruleset is coming. Self-Found characters cannot use the auction house. The Reagent Economy perk removes the need for vendor reagents. Raw meat and fish can sit in the reagent bag, where the addon did not count them. In each case Closest Vendor sent the player on a trip that was useless or warned for no reason.

## What Changes

- Never offer an auctioneer to a Self-Found character.
- Watch, show and buy no class reagents while the Reagent Economy perk is known.
- Count food, drink and pet food in the reagent bag. Never count that bag as free space.
- Keep a placed game waypoint when the game refuses to track it.
- Show the Self-Found state and the perk in the debug report.

## Impact

Affects the game reads in Adapter, the auction gate in Controller, the watch list in Reagents and the game waypoint in Nav. Saved settings stay the same. The Camelot TOC gets interface 16002 only when the patch is released.
