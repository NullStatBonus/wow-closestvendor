# Store listing

Copy-ready text and field values for the CurseForge and Wago projects. Create the projects first, then add their IDs to both TOC files (see [publishing.md](publishing.md)). Confirm category names and field limits on the site forms, and pick the closest match if a name differs.

## Fields

| Field | Value |
|---|---|
| Project name | Closest Vendor |
| Slug / URL name | closest-vendor (use whatever is free) |
| Summary (one line, keep under 250 characters) | Find nearby vendors and trainers for repairs, full bags and low supplies. Compare destinations, see known roles with NorgannonDB and choose the sound channel for alerts. |
| Main category | Map & Minimap |
| Additional categories | Bags & Inventory, Miscellaneous |
| Game versions | Classic Era (1.15.x) and WoW Forever (1.60.x). The packager reads `## Interface` from each TOC: 11509 for `ClosestVendor_Vanilla.toc`, 16001 for `ClosestVendor_Camelot.toc`. |
| License | MIT |
| Source code URL | `https://github.com/NullStatBonus/wow-closestvendor` |
| Issues URL | `https://github.com/NullStatBonus/wow-closestvendor/issues` |
| Relations | Optional dependencies: TomTom (`tomtom` on CurseForge), WaypointUI (`waypointui` on CurseForge) and NorgannonDB. The addon works without any of them. |
| Tags | vendor, repair, ammo, reagent, food, water, profession, trainer, navigation, waypoint, quality of life, classic, forever |
| Release type | Release (use Beta for pre-release tags) |
| Changelog | Taken from `CHANGELOG.md` by the packager; nothing to type. |
| Donations | none |

## Description

Paste this into the description box (CurseForge and Wago both take Markdown or HTML; use the Markdown editor if offered). Image URLs point to `main` on GitHub so they render automatically on both sites once merged.

---

![Closest Vendor — Always routed to the nearest vendor for your immediate need](https://raw.githubusercontent.com/NullStatBonus/wow-closestvendor/main/docs/images/hero-banner.jpg)

**Always routed to the closest vendor for your immediate need.**

Stop tabbing out to look up where to repair, dump full bags, or restock mid-quest. Closest Vendor watches what matters, asks once when you run low, and drops a waypoint straight to the nearest friendly vendor, trainer, or auctioneer who can help.

![How Closest Vendor works: Need Detected, Instant Prompt, Closest Route](https://raw.githubusercontent.com/NullStatBonus/wow-closestvendor/main/docs/images/workflow-routing.jpg)

### Speaks up only when you need it

- **Full bags:** routes to the closest vendor you can sell to.
- **Low durability:** routes to the closest repair vendor.
- **Low ammo (hunters & ranged):** routes to the closest vendor selling arrows or bullets, and can automatically refill your quiver or ammo pouch at any merchant.
- **Low class reagents:** watches reagents for spells you know, routes to the closest seller, and can optionally top you up at merchants (off by default).
- **Low food, water, or pet food:** routes to the closest seller. Tracks hunter pet diets in every game language. Mages and warlocks who can conjure food/water or create a Healthstone get a reminder instead of a vendor trip.
- **Profession skill caps:** routes to the closest trainer you have visited when you are ready for the next tier. With **NorgannonDB** installed, routes only to trainers who teach that tier (Artisan included).

### Status window, alerts & safe previews

![Closest Vendor Status Window, One-Click Prompt, and Toast Notification](https://raw.githubusercontent.com/NullStatBonus/wow-closestvendor/main/docs/images/ui-showcase.jpg)

- **Compare vendors** · A red **! Low** label marks rows that need attention. Click a row for the closest destination. Use the borderless chevron on the right to compare distances and known NPC titles from optional NorgannonDB. The recommended vendor starts selected. Press **Set waypoint** to start navigation.
- **Notification sounds** · Use the Notices tab in Appearance to choose Toast or Warning, and to set the place, size and opacity for this addon or for all compatible addons. The Theme tab colors the windows. Under Sound, choose Silent or select a game or sound-pack cue and its volume channel. Press Play to listen.
- **Find supplies before you run out:** type `/cvn find Moonberry Juice` (or use **Find supplies** on Home) to see the closest known sellers of any food, drink, pet food, or class reagent and set a waypoint in one click.
- **Try it safely in 10 seconds:** type `/cvn demo` for an interactive tour of prompts, toasts, and routes (your previous waypoint is restored when it ends), or `/cvn preview notice/hud/prompt` for a single safe sample.

### Get started

Install and type `/cvn demo` for a quick tour, or `/cvn` to open settings. The cog on the status window opens the same page (also under **Options > AddOns > Closest Vendor**). Choose **Restock** to open Ammo, Reagents or Supplies. On Classic Era and WoW Forever, use **Profiles** to share thresholds, restock rules, sounds and window positions, or keep separate settings for each character. See the [Commands & Settings Reference](https://github.com/NullStatBonus/wow-closestvendor/blob/main/docs/commands.md) and [Player Guide](https://github.com/NullStatBonus/wow-closestvendor/blob/main/docs/guide.md) on GitHub for full details.

### Good to know

- Ammo refills are automatic by default. Use `/cvn buy ask` for confirmation. Best-grade selection waits for matching ammo to load.
- Ammo and reagent orders skip incomplete offers. Chat shows the request and quoted cost. Check your bags for delivery.
- Your latest map pin takes precedence when the demo ends.

- **Ships with about 900 vendors, smarter as you play:** learns every vendor, trainer, and auctioneer you open across your account — especially helpful in WoW Forever's new zones.
- **Works with your favorite waypoint addon:** supports **TomTom**, **WaypointUI**, and the built-in map pin (choose your priority with `/cvn nav`). Classic Era requires TomTom to show a directional arrow.
- **No nagging, combat- & instance-safe:** asks one question at a time, respects "No" until conditions change, waits while you are dead, in combat, or inside dungeons, raids, and battlegrounds, and automatically skips hostile or opposite-faction NPCs once seen.
- **NorgannonDB integration (optional):** if NorgannonDB is installed, Closest Vendor automatically uses its vendors in WoW Forever's new zones and its tiered profession trainers without copying data.
- **Item search note:** food, drink, and pet food are matched by vendor category rather than exact stock, so `/cvn find` may list a seller that does not carry a specific item. Class reagents are exact.
- **Need help?** Type `/cvn debug on`, repeat the issue, then type `/cvn log` and post the report on [GitHub Issues](https://github.com/NullStatBonus/wow-closestvendor/issues).

---

## Gallery images & screenshots

Ready-to-upload promotional assets in `docs/images/`:

1. `docs/images/hero-banner.jpg` — Hero banner / store cover image.
2. `docs/images/workflow-routing.jpg` — 3-step workflow visual ("Need Detected → Instant Prompt → Closest Route").
3. `docs/images/ui-showcase.jpg` — Status window, prompt, and toast notification showcase.

In-game screenshots to capture for additional gallery slots (1920×1080 or larger, UI scale unchanged, chat frame clear of private info):

1. The question with a vendor name and zone (`/cvn test sell`).
2. The repair question (`/cvn test repair`).
3. The settings page under Options, AddOns.
4. A TomTom arrow or the map waypoint after answering Yes.
5. The ammo question for a hunter (`/cvn test arrows`).
6. The chat line after an ammo purchase.
7. The status window with a few lines, one of them red.
8. The Status window settings page.

## After creating the projects

Both IDs are in both TOC files (`## X-Curse-Project-ID`, `## X-Wago-ID`). With the repository secrets `CF_API_TOKEN` and `WAGO_API_TOKEN` set, every `vX.Y.Z` tag publishes to both sites (see [publishing.md](publishing.md)). Update the pasted description and summary on each site whenever this file changes; the sites do not read it.

For testers: Closest Vendor works with the CheckThat test runner (`/cvn testsettings on` / `off` isolates your settings during a test run) and behaves identically without it.
