# Closest Vendor — FAQ & Troubleshooting

![Closest Vendor — Always routed to the nearest vendor for your immediate need](images/hero-banner.jpg)

**[Overview](../README.md)** · **[Player Guide](guide.md)** · **[Commands & Settings](commands.md)** · **FAQ & Troubleshooting** · **[Changelog](../CHANGELOG.md)**

---

Edge cases, limitations, and how to report a problem.

## Settings

**What does ! Low mean?** A count reached its warning threshold. Shift-drag a row to move the unlocked window without starting a route.

**Why does the status window say Preview?** The window shows sample rows during a preview or move. Live rows show only **Closest Vendor** in the title.

**Why did settings change on another character?** Both characters may use the same profile. Open `/cvn settings profiles`. Choose **Switch profile** to use your personal settings, then **Copy From** if you want an independent copy.

**Where are the toast size, opacity and position settings?** Open **Appearance → Notices**. After the update, notices from an older version join the shared stack. Turn on **Show in its own group** to get your old place, size and opacity back. Choose **Only this addon** or **All compatible addons** before you change them.

**Why is Profiles unavailable?** CheckThat locks profile edits while test settings are active. Finish the run first. Outside a run, use `/cvn testsettings off` to restore your settings. If the game cannot identify your character, use `/reload` and try again. If the saved profile cannot load, keep your saved variables and use `/cvn log` to report the problem. Reinstall the complete package if its bundled LibThatThat 1.0.17 files are missing.

**Why did a purchase wait?** Only one question can be open. When ammo and reagents both ask first, the second question follows your answer to the first. If a different question was open, answer it, then reopen the merchant window to review the current offer. Closing a question never buys an item.

**Why did a vendor question wait?** Another question was open, such as a purchase review. The warning is kept. It asks within a few seconds after you close the other question, if you still need the vendor. Hiding the interface with Alt-Z also closes a vendor question without an answer. It comes back when the interface does.

**Where are the restock controls?** Open **Restock** and choose **Ammo**, **Reagents** or **Supplies**. The controls use the same settings window as Home. Turn on the matching warning on Home to edit its threshold.

## Vendors, trainers & reputation

**Why did clicking a row set a waypoint?** Clicking a row routes to the closest eligible destination. Use the borderless chevron at the right edge to compare other vendors. The arrow appears only when alternatives exist. The highlighted row starts on the recommended vendor. Changing this selection leaves the waypoint alone until you press **Set waypoint**. In **Choose a destination**, clicking **This map** or **Closest** sets the waypoint immediately.

- **Reputation & faction:** Opposite-faction vendors are always skipped. Each character remembers vendors, trainers, and auctioneers seen as **Unfriendly or Hostile** (target, mouseover, or nameplate) — including goblin auction houses — and skips them. Neutral vendors taught by another character (such as faction/clan quartermasters) are used only after the current character has seen them at Neutral or better or opened them.
- **Unvisited trainers:** Without NorgannonDB, you must open a profession trainer once before Closest Vendor can route to one. It watches only professions it has seen at a trainer or in your crafting window, and re-learns trainer names if you change client language.
- **WoW Forever custom/reshaped zones:** Vendors unique to WoW Forever are unknown until visited (unless NorgannonDB is installed; Darkspear Islands has no shipped/NorgannonDB vendors). Coordinates in reshaped Vanilla zones may be slightly off until you visit the NPC.

## Profession skill tiers

- Caps at **300** (never prompts once your limit is 300) and waits until your character meets the level requirement for the next tier (level 10 for Journeyman, 20 for Expert).
- Without NorgannonDB, **Artisan** (after 225) is not routed because only a few specific trainers teach it; with NorgannonDB installed, Artisan trainers are routed by tier title.

## Ammo, reagents & supplies

- **Missing refill?** A request in chat can still fail. Check your bags. Reopen the vendor if the price or batch changed, or if item data was missing. The addon skips offers with unclear currency costs. The `best` option waits for all matching grades to load.

- **Ammo:** Works on every profile. The settings need a bow, crossbow or gun that you carry or equip. Warnings and buying need it equipped. Counts equipped ammo (including bags). Does not watch thrown weapons or wands. Auto-buying fills only matching quivers/ammo pouches (never ordinary bags), ignores the ammo slot stack, and ranks `best` by required item level (the game does not expose ammo DPS).
- **Reagents:** Counts bags only (not bank), tracks only your highest known rank of each spell, and does not cover rogue poisons. Reagent auto-buying places items in ordinary bags only and buys whole vendor stacks/batches without exceeding your target count, taking any ammo purchase at the same merchant into account.
- **No reagent warnings on WoW Forever?** The **Reagent Economy** perk removes the need for vendor reagents. The debug report shows if the addon sees the perk.
- **Food, water & pet food:** Counts your bags and the WoW Forever reagent bag (not bank) and never auto-buys. Some pets eat only meat or fish, which few vendors sell.

## Distance, maps & instances

- **Map pin still visible?** If the addon cannot read the pin, it leaves it alone. A pin you place during the demo takes precedence over the old route.

- Distances are **straight-line** on your current continent, not walking paths. Cities count as their own map separate from the surrounding zone.
- Some WoW Forever maps can refuse the tracking arrow of a game waypoint. The pin still shows on the map.
- Auction house routing is not used for **Self-Found** characters.
- Auction house routing uses straight-line distance and does not check item prices or whether an item is listed.
- TomTom may refuse waypoints set while you are still inside an instance (chat tells you if it does).

## Other

- The status window may lag a fraction of a second behind rapid bag/ammo/skill changes. If a UI scale change pushes it off-screen, run `/cvn hud reset`.
- A saved sound pack that becomes unavailable keeps its name and stays silent. Play stays disabled until the pack returns or you select another cue. Check the volume slider for the selected channel. Choose **Silent** to mute reminder sounds.
- If a vendor has no title, NorgannonDB is absent, incompatible or missing the role. You can still compare distances and select a destination.
- Addon text is currently English only — see [localization.md](localization.md) to contribute translations.

## Reporting a problem

If the report window cannot open, reload the interface and try again. Your history stays out of chat.

1. Type `/cvn debug on`.
2. Repeat what went wrong.
3. Type `/cvn log` to open the report window (no character name is included).
4. Copy the report (`Ctrl+A`, `Ctrl+C`) and open an [issue](https://github.com/NullStatBonus/wow-closestvendor/issues) with a short description and your client (**Classic Era** or **WoW Forever**).
5. Type `/cvn debug off` to stop recording.
