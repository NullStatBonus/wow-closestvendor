# Closest Vendor

![Closest Vendor — Always routed to the nearest vendor for your immediate need](docs/images/hero-banner.jpg)

**Never waste a trip or tab out looking for a vendor again.** Closest Vendor is a World of Warcraft addon for **Classic Era** and **WoW Forever** that always routes you to the closest vendor, trainer, or auctioneer that fulfills your immediate need — right when your gear wears down, your bags fill up, or your ammo, reagents, food, water, or profession skill runs low.

It asks first, asks once ("No means no"), stays quiet in combat and dungeons, and skips hostile or opposite-faction NPCs automatically.

[Quick start](#quick-start) · [What it watches](#what-it-watches) · [Status window](#status-window--notifications) · [Install](#install) · [Commands & Settings](docs/commands.md) · [Player Guide](docs/guide.md)

## Quick start

1. Install **Closest Vendor** from CurseForge or Wago, or copy the `ClosestVendor` folder into your AddOns folder (see [Install](#install)).
2. Type `/cvn demo` in chat for a safe, interactive tour of prompts, notifications, and routes (your previous waypoint is restored when it finishes).
3. Type `/cvn` to open settings, or `/cvn find Moonberry Juice` to locate a supply before you run low.

![How Closest Vendor works: Need Detected, Instant Prompt, Closest Route](docs/images/workflow-routing.jpg)

### Built for every playstyle

| Playstyle | How Closest Vendor helps |
|---|---|
| **Levelers & questers** | Catches full bags, low durability, and profession skill caps mid-zone and points you to the closest stop on your map — or the nearest one across the border. |
| **Hunters** | Tracks arrows/bullets and pet food (by pet diet, in any game language) and automatically refills your quiver or ammo pouch at merchants. |
| **Casters & healers** | Watches class reagents for spells you know, offers optional merchant auto-restock, and reminds mages and warlocks to conjure food/water or craft a Healthstone instead of visiting a vendor. |
| **Dungeon, raid & PvP players** | Stays silent inside instances, holds alerts until you exit, and lets you route from the status window anchored to your hearthstone or last outside location. |
| **Minimalist & OLED UI users** | Borderless, pure-black, dimmable status HUD and compact toast notifications — zero screen clutter, works with TomTom, WaypointUI, or the built-in map pin. |

## What it watches

Every threshold is customizable per character in `/cvn` or via [slash commands](docs/commands.md):

- **Durability** (default **20%**) — routes to the closest repair vendor (also covers selling).
- **Bags** (default **2**) — routes to the closest vendor you can sell to when free slots run low.
- **Ammo** (default **200**) — routes to the closest arrow or bullet seller, and automatically refills your quiver or ammo pouch at merchants.
- **Class reagents** (default **5**) — tracks reagents for spells you know, routes to the closest seller, and can optionally restock them at merchants (off by default).
- **Food, water & pet food** (default **5**) — routes to the closest seller; tracks hunter pet diets in any language; reminds mages and warlocks to conjure food/water or create a Healthstone instead.
- **Professions** (default **10**) — routes to the closest trainer within 10 points of your skill cap when you are high enough level for the next tier (supports Artisan tiers automatically with **NorgannonDB**).
- **Find a supply anytime** — type `/cvn find <item name or link>` (or use **Find supplies** on Home) to pick from the nearest sellers before you run out.

See the [Player Guide](docs/guide.md) for priority order, cross-map prompts, merchant auto-buying rules, instance anchors, and auction house routing.

## Status window & notifications

![Closest Vendor Status Window, One-Click Prompt, and Toast Notification](docs/images/ui-showcase.jpg)

- **At-a-glance HUD:** Only appears when something qualifies, highlights low items in red with a **Low** label, and supports one-click routing (even in combat).
- **Other sellers (`>` arrow):** Click a row's arrow to pick from up to three alternative nearby vendors (or the closest auctioneer if enabled).
- **Clean notifications & sounds:** Compact **Toast** (default) or **Warning** text with your choice of sound, including any LibSharedMedia sound pack (SharedMedia, DBM, BigWigs, WeakAuras).
- **OLED-friendly & customizable:** Pure-black borderless default, adjustable scale, opacity (down to `0%` transparent background), color picker, and position lock.

## Works with your setup

- **Waypoints:** Automatically uses **TomTom**, **WaypointUI**, or the built-in map waypoint (Classic Era needs TomTom for a directional arrow; without it, coordinates print in chat). Pick your preferred order with `/cvn nav`.
- **Vendor database:** Ships with **about 900** vendors and learns every vendor, trainer, and auctioneer you visit across your account. If **NorgannonDB** is installed, Closest Vendor also uses its WoW Forever new-zone vendors and tiered profession trainers automatically.
- **Respects your gameplay:** Prompts wait during combat, death, dungeons, raids, and battlegrounds; hostile and opposite-faction NPCs are skipped automatically.

## Install

Install via CurseForge or Wago, or copy the `ClosestVendor` folder into your AddOns directory:

- **Classic Era:** `World of Warcraft/_classic_era_/Interface/AddOns/` (`ClosestVendor_Vanilla.toc`)
- **WoW Forever:** `World of Warcraft/<forever folder>/Interface/AddOns/` (`ClosestVendor_Camelot.toc`)

## Documentation

| Guide | What you'll find |
|---|---|
| [Commands & Settings Reference](docs/commands.md) | Most-used commands cheat sheet, every `/cvn` command and limit, and the settings window walkthrough. |
| [Player Guide & Limitations](docs/guide.md) | Priority rules, cross-map prompts, auto-buying, Status window, instances, Auction house, NorgannonDB, and edge cases. |

## Problems?

1. Type `/cvn debug on`.
2. Repeat what went wrong.
3. Type `/cvn log` to open the report window (no character name is included).
4. Copy the report (`Ctrl+A`, `Ctrl+C`) and open an [issue](https://github.com/NullStatBonus/wow-closestvendor/issues) with a short description and your client (Classic Era or WoW Forever).
5. Type `/cvn debug off` to stop recording.

## For developers & license

See [CONTRIBUTING.md](CONTRIBUTING.md), [docs/publishing.md](docs/publishing.md), and [docs/localization.md](docs/localization.md). Run `make test` for Lua and Python tests and `make check` for TOC/version checks.

Licensed under MIT ([LICENSE](LICENSE)). Vendor data comes from [pfQuest](https://github.com/shagu/pfQuest) (MIT) and wago.tools; see [THIRD_PARTY.md](THIRD_PARTY.md).
