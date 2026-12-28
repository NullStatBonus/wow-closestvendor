# Closest Vendor

![Closest Vendor — Always routed to the nearest vendor for your immediate need](docs/images/hero-banner.jpg)

**[Player Guide](docs/guide.md)** · **[Commands & Settings](docs/commands.md)** · **[FAQ & Troubleshooting](docs/faq.md)** · **[Changelog](CHANGELOG.md)**

---

**Never waste a trip or tab out looking for a vendor again.** Closest Vendor is a World of Warcraft addon for **Classic Era** and **WoW Forever** that always routes you to the closest vendor, trainer, or auctioneer that fulfills your immediate need — right when your gear wears down, your bags fill up, or your ammo, reagents, food, water, or profession skill runs low.

For routes, it asks first, asks once ("No means no"), stays quiet in combat and dungeons, and skips hostile or opposite-faction NPCs automatically.

Ammo refills are automatic by default. Use `/cvn buy ask` to review the merchant, quantity and cost before you click **Buy**. Chat shows the quantity requested and quoted price. Check your bags for delivery. The addon skips incomplete offers and waits for matching ammo grades to load in `best` mode.

The demo keeps your latest map pin. Closest Vendor leaves the game waypoint alone if it cannot verify ownership during cleanup.

## Install & quick start

1. Install **Closest Vendor** from CurseForge or Wago with your addon manager.
2. Type `/cvn demo` in chat for a safe, interactive tour of prompts, notifications, and routes (your previous waypoint is restored when it finishes).
3. Type `/cvn` to open settings and choose **Restock** for Ammo, Reagents and Supplies, or `/cvn find Moonberry Juice` to locate a supply before you run low.

<details>
<summary>Manual installation</summary>

1. Copy the `ClosestVendor` folder into your AddOns directory:
   - **Classic Era:** `World of Warcraft/_classic_era_/Interface/AddOns/` (`ClosestVendor_Vanilla.toc`)
   - **WoW Forever:** `World of Warcraft/_forever_/Interface/AddOns/` (`ClosestVendor_Camelot.toc`)
2. Restart WoW or type `/reload`.

</details>

![How Closest Vendor works: Need Detected, Instant Prompt, Closest Route](docs/images/workflow-routing.jpg)

### Built for every playstyle

| Playstyle | How Closest Vendor helps |
|---|---|
| **Levelers & questers** | Catches full bags, low durability, and profession skill caps mid-zone and points you to the closest stop on your map — or the nearest one across the border. |
| **Hunters** | Tracks arrows/bullets and pet food (by pet diet, in any game language) and automatically refills your quiver or ammo pouch at merchants. |
| **Casters & healers** | Watches class reagents for spells you know, offers optional merchant auto-restock, and reminds mages and warlocks to conjure food/water or craft a Healthstone instead of visiting a vendor. |
| **Dungeon, raid & PvP players** | Stays silent inside instances, holds alerts until you exit, and lets you route from the status window anchored to your hearthstone or last outside location. |
| **Minimalist & OLED UI users** | Borderless, dimmable status HUD with a Black theme and compact toast notifications — zero screen clutter, works with TomTom, WaypointUI, or the built-in map pin. |

## What it watches

**Profiles** · Open `/cvn settings profiles` to share settings and window positions. The header names your active profile. Existing characters keep their own settings. New characters use **Default**. Switch profiles to change which settings you use, or copy a profile to start with the same values.

Change thresholds for the active profile in `/cvn` or via [slash commands](docs/commands.md):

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

- **Status window** · Click the cog next to **Closest Vendor** to open settings. A red **! Low** label marks warnings. Click a row to route to the closest eligible destination. Click the borderless chevron on the right to compare alternatives.
- **Other vendors** · The recommended vendor starts selected. Compare up to four destinations and press **Set waypoint** to confirm. With NorgannonDB, known NPC titles appear beside names.
- **Notifications** · Under **Appearance**, use the **Notices** tab to choose Toast or Warning. Set the place, size and opacity of toasts for this addon or for all compatible addons. The **Theme** tab does the same for the windows. Use the **Sound** tab to pick a cue and volume channel for the active profile. Press **Play** to listen. The debug report includes the channel, theme, notice look and library versions.
- **OLED-friendly & customizable:** A **Black** theme, no borders, adjustable size, opacity (down to `0%` transparent background), color picker, and position lock.

## Works with your setup

- **Waypoints:** Automatically uses **TomTom**, **WaypointUI**, or the built-in map waypoint (Classic Era needs TomTom for a directional arrow; without it, coordinates print in chat). Pick your preferred order with `/cvn nav`.
- **Vendor database:** Ships with **about 900** vendors and learns every vendor, trainer, and auctioneer you visit across your account. If **NorgannonDB** is installed, Closest Vendor also uses its WoW Forever new-zone vendors and tiered profession trainers automatically.
- **Respects your gameplay:** Prompts wait during combat, death, dungeons, raids, and battlegrounds; hostile and opposite-faction NPCs are skipped automatically.

## Essential commands

`/closestvendor` works the same as `/cvn`.

| Command | What it does |
|---|---|
| `/cvn` | Opens the settings window (**Home**). |
| `/cvn demo` | Runs a safe interactive tour (restores your waypoint afterward). |
| `/cvn find <item>` | Lists the closest known sellers of a food, drink, pet food, or reagent. |
| `/cvn nav <method>` | Picks your preferred waypoint method (`auto`, `tomtom`, `waypointui`, `native`). |
| `/cvn hud lock` / `unlock` | Locks or unlocks dragging the status window (`/cvn hud reset` resets position). |
| `/cvn debug on` / `/cvn log` | Records diagnostics and opens a copyable bug report. |

See [Commands & Settings](docs/commands.md) for every `/cvn` command, threshold limit, and `/cvn get`/`set` key.

## Guides & help

- **[Player Guide](docs/guide.md)** — Priority rules, cross-map prompts, auto-buying, Status window, instances, Auction house routing, and NorgannonDB.
- **[Commands & Settings](docs/commands.md)** — Complete `/cvn` command reference, `/cvn get`/`set` keys, and the settings window walkthrough.
- **[FAQ & Troubleshooting](docs/faq.md)** — Limitations, good-to-know edge cases, and step-by-step bug reporting.
- **[Changelog](CHANGELOG.md)** — Release history.

## Contributing & license

See [CONTRIBUTING.md](CONTRIBUTING.md), [docs/publishing.md](docs/publishing.md), and [docs/localization.md](docs/localization.md). Run `make test` for Lua and Python tests and `make check` for TOC/version checks.

Licensed under MIT ([LICENSE](LICENSE)). Vendor data comes from [pfQuest](https://github.com/shagu/pfQuest) (MIT) and wago.tools; see [THIRD_PARTY.md](THIRD_PARTY.md).
