# Player Guide & Limitations

[← Back to README](../README.md) · [Commands & Settings →](commands.md)

Everything you need to get the most out of Closest Vendor — how it chooses vendors, how the status window and auto-restock behave, and why certain edge cases work the way they do.

## Contents

- [How warnings & prompts work](#how-warnings--prompts-work)
- [Waypoints & cross-map choices](#waypoints--cross-map-choices)
- [Automatic buying at merchants](#automatic-buying-at-merchants)
- [Status window](#status-window)
- [Find a supply before you run low](#find-a-supply-before-you-run-low)
- [Dungeons, raids & battlegrounds](#dungeons-raids--battlegrounds)
- [Auction house routing](#auction-house-routing)
- [How it finds vendors & trainers](#how-it-finds-vendors--trainers)
- [Limitations & good to know](#limitations--good-to-know)

---

## How warnings & prompts work

Closest Vendor watches your immediate needs and **asks one question at a time** in priority order:

1. **Durability** (default **20%**) — routes to the closest repair vendor.
2. **Ammo** (default **200**) — with a bow, crossbow, or gun equipped, routes to the closest vendor selling arrows or bullets.
3. **Class reagents** (default **5**) — watches reagents for spells you actually know (Mage: Arcane Powder, Rune of Teleportation, Rune of Portals; Rogue: Flash Powder; Priest: Holy/Sacred Candle; Paladin: Symbol of Kings/Divinity; Shaman: Ankh; Druid: Rebirth seeds, Wild Berries, Wild Thornroot). You can toggle each reagent individually.
4. **Food** (default **5**) — counts all food in bags (bought, cooked, looted, or conjured) for all classes.
5. **Water** (default **5**) — mana classes only (Mage, Priest, Paladin, Shaman, Druid, Warlock, Hunter). Warriors and rogues never see water prompts.
6. **Pet food** (default **5**) — hunters with a pet out. Reads your pet's diet automatically (Meat, Fish, Bread, Cheese, Fruit, Fungus) in every game language.
7. **Bags** (default **2** free slots) — routes to the closest vendor you can sell to.
8. **Professions** (default **10** points below your current tier cap) — asks on skill-ups and crafts once your character level is high enough for the next tier.

**Smart bundling & zero nagging:**
- A **repair** or **ammo** trip also covers selling, so you are not asked twice. A food, water, or pet food trip does not cover selling.
- **No means no:** declining a prompt silences that warning until the condition clears and moves on to the next active need.
- **Self-made supplies:** Mages who know Conjure Food or Conjure Water, and Warlocks who know Create Healthstone (with none in bags), receive a one-time notification reminder instead of a vendor prompt.
- **Combat, death & zone changes:** New questions wait while you are dead, a ghost, or in combat. An already-open question stays clickable during combat, but is withdrawn if you change zones or enter an instance (then re-evaluated from your new location or after you exit).
- If no known vendor sells what you need, Closest Vendor prints a single chat message and moves on without popping a dialog.

---

## Waypoints & cross-map choices

When you click **Yes**, Closest Vendor sets your waypoint using the first available method (or your chosen priority from `/cvn nav`):

1. **TomTom** (Classic Era and WoW Forever)
2. **WaypointUI** (WoW Forever)
3. **Built-in map waypoint** (WoW Forever)
4. **Chat coordinates** (Classic Era without TomTom — Classic Era has no built-in waypoint API, so install TomTom if you want an arrow)

### When the closest vendor is on another map

If a vendor across a zone border is closer than the nearest vendor on your current map, the prompt lists both with zone and distance and gives you three buttons: **your-map vendor**, **closest vendor**, and **Cancel**.

- Your **Preferred target** (`map` by default, or `distance` via `/cvn prefer distance`) decides which button comes first.
- Switch to **Navigate without asking** (`/cvn choice auto`) to drop the waypoint immediately using your preference, with a chat line and on-screen notification naming both choices.

---

## Automatic buying at merchants

Both buying features close their confirmation popup automatically if you close the merchant window, and never buy if the merchant changes before you confirm.

- **Ammo buying (on by default, automatic):** At any merchant, while a bow, crossbow, or gun is equipped, Closest Vendor fills your quiver or ammo pouch with your chosen grade for arrows and bullets (`equipped`, `best`, or `cheapest`). It buys only what you can afford and reports purchases in chat.
- **Reagent buying (off by default, asks first):** At any merchant selling your class reagents, Closest Vendor can top you up to your target count (default **20**), counting what is already in your bags, respecting gold and free ordinary-bag space, and reporting purchases in chat. You can switch it to automatic (`/cvn reagentbuy auto`) or turn off individual reagents.

---

## Status window

![Closest Vendor Status Window, One-Click Prompt, and Toast Notification](images/ui-showcase.jpg)

The status window is a lightweight, movable HUD that tracks your supplies and warnings at a glance.

- **Never empty:** Only appears when at least one row qualifies. Rows turn red with a warning symbol and **Low** label when they hit their threshold. If the game cannot read a value, the row hides instead of showing `0`.
- **Visibility per group:** Rows belong to six groups — **Ammo, Reagents, Supplies, Bag space, Durability, Professions** — each set to **Only when low** (default), **Always**, or **Never** in **Appearance > Status window** or with `/cvn hud row <group> low|always|never`.
- **One-click routing:** Click any row to set a waypoint to the closest vendor immediately — no confirmation popup, and it works in combat. Profession rows route only while near their skill cap and when a trainer is known.
- **Pick another seller (`>` arrow):** Any row with multiple known sellers shows a small arrow on the right. Click it to view the closest seller (marked) plus up to three alternatives with zone and distance (including the closest auctioneer if Auction house routing is enabled). Press Escape or click outside to close.
- **Display-only rows:** **Soul Shards** (Warlock), **Blinding Powder** (Rogue), and **Conjured Food / Conjured Water** (Mage) appear when **Reagents** is set to **Always**. They show counts only and cannot be clicked to route.
- **Move, lock & customize:** Drag the title bar or Shift-drag anywhere on the window; lock it in **Appearance > Status window** or with `/cvn hud lock`. Scale (`50–200%`), background opacity (`0–100%`, where `0` draws no background at all), text/icon opacity (`20–100%`), and background color (pure black by default) are all adjustable.
- **OLED-friendly:** No border, no bright fixed fills, pure black default background, and dimmable text/icons.

---

## Find a supply before you run low

Type `/cvn find <name or item link>` (for example, `/cvn find Moonberry Juice`) or use the **Find supplies** box at the bottom of the **Home** settings page.

- Searches food, drink, pet food, and your class reagents (case-insensitive partial names or pasted item links).
- One matching item opens the seller list immediately; 2–8 matches open an item picker at your cursor; more than 8 asks for a more specific name.
- Sellers follow the same faction, reputation, instance anchor, and auction-house rules as a status-window click.
- **Note:** Food, drink, and pet food are matched by vendor category (not exact stock), so a listed vendor may not carry that exact item. Class reagents are exact.

---

## Dungeons, raids & battlegrounds

Inside an instance, Closest Vendor stays quiet and holds prompts until you leave — so a full-bags alert in a battleground or dungeon is never lost or distracting mid-pull.

- Clicking a **status window row** while inside an instance still works by searching around an anchor:
  - **Battlegrounds:** always searches near your last position outside.
  - **Dungeons & raids:** searches near your **hearthstone inn** by default (`/cvn anchor hearth`), falling back to your last outside position if you haven't set your hearthstone since installing the addon. Switch anytime with `/cvn anchor last`.
- Chat notes when a waypoint was calculated from an anchor.

---

## Auction house routing

Off by default; enable in **Navigation** or with `/cvn ah on`.

- When enabled, clicking a status-window row for a tradeable item routes to the closest **auctioneer** if one is closer than a vendor (and includes the closest auctioneer in the `>` "Other sellers" list).
- Ignored inside instances.
- Ships with **28 auctioneers** and learns any new ones you visit.

---

## How it finds vendors & trainers

Closest Vendor ships with **about 900 vendors** (Vanilla database) and gets smarter automatically as you play:

- **Vendors:** Every merchant you open is recorded account-wide with its position, repair ability, and what ammo, reagents, food, and drink it sells. Learned vendors override shipped data for the same NPC. Small movement steps (within 0.5% of the map) keep the saved spot steady.
- **Trainers:** No trainers are shipped by default. Opening any profession trainer records its location and taught professions account-wide.
- **WoW Forever new zones:** Vendors you open in **Mount Hyjal, Riverglades, Zephras Isle, Darkspear Islands, and Shen'dralas** are learned automatically as you visit them.

### Optional: NorgannonDB

If the **NorgannonDB** addon is installed, Closest Vendor automatically reads:
- Vendors in WoW Forever's new zones (nothing is copied or saved into Closest Vendor).
- Profession trainers everywhere along with the skill tier each teaches — enabling accurate routing for **Artisan** (225+) trainers.

Priority order for the same NPC: **your own visit > NorgannonDB > shipped list**.

---

## Limitations & good to know

### Vendors, trainers & reputation
- **Reputation & faction:** Opposite-faction vendors are always skipped. Each character remembers vendors, trainers, and auctioneers seen as **Unfriendly or Hostile** (target, mouseover, or nameplate) — including goblin auction houses — and skips them. Neutral vendors taught by another character (such as faction/clan quartermasters) are used only after the current character has seen them at Neutral or better or opened them.
- **Unvisited trainers:** Without NorgannonDB, you must open a profession trainer once before Closest Vendor can route to one. It watches only professions it has seen at a trainer or in your crafting window, and re-learns trainer names if you change client language.
- **WoW Forever custom/reshaped zones:** Vendors unique to WoW Forever are unknown until visited (unless NorgannonDB is installed; Darkspear Islands has no shipped/NorgannonDB vendors). Coordinates in reshaped Vanilla zones may be slightly off until you visit the NPC.

### Profession skill tiers
- Caps at **300** (never prompts once your limit is 300) and waits until your character meets the level requirement for the next tier (level 10 for Journeyman, 20 for Expert).
- Without NorgannonDB, **Artisan** (after 225) is not routed because only a few specific trainers teach it; with NorgannonDB installed, Artisan trainers are routed by tier title.

### Ammo, reagents & supplies
- **Ammo:** Counts equipped ammo (including bags). Does not watch thrown weapons or wands. Auto-buying fills only matching quivers/ammo pouches (never ordinary bags), ignores the ammo slot stack, and ranks `best` by required item level (the game does not expose ammo DPS).
- **Reagents:** Counts bags only (not bank), tracks only your highest known rank of each spell, and does not cover rogue poisons. Reagent auto-buying places items in ordinary bags only and buys whole vendor stacks/batches without exceeding your target count, taking any ammo purchase at the same merchant into account.
- **Food, water & pet food:** Counts bags only (not bank) and never auto-buys. Some pets eat only meat or fish, which few vendors sell.

### Distance, maps & instances
- Distances are **straight-line** on your current continent, not walking paths. Cities count as their own map separate from the surrounding zone.
- Auction house routing uses straight-line distance and does not check item prices or whether an item is listed.
- TomTom may refuse waypoints set while you are still inside an instance (chat tells you if it does).

### Other
- The status window may lag a fraction of a second behind rapid bag/ammo/skill changes. If a UI scale change pushes it off-screen, run `/cvn hud reset`.
- SharedMedia sounds require the addon providing them to stay enabled; if disabled, Closest Vendor falls back to Whisper ping while preserving your saved choice.
- Addon text is currently English only — see [localization.md](localization.md) to contribute translations.
