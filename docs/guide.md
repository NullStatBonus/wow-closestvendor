# Closest Vendor — Player Guide

![Closest Vendor — Always routed to the nearest vendor for your immediate need](images/hero-banner.jpg)

**[Overview](../README.md)** · **Player Guide** · **[Commands & Settings](commands.md)** · **[FAQ & Troubleshooting](faq.md)** · **[Changelog](../CHANGELOG.md)**

---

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
- [Limitations & good to know](faq.md)

---

## How warnings & prompts work

Closest Vendor watches your immediate needs and **asks one question at a time** in priority order:

1. **Durability** (default **20%**) — routes to the closest repair vendor.
2. **Ammo** (default **200**) — with a bow, crossbow, or gun equipped, routes to the closest vendor selling arrows or bullets. Works on every profile.
3. **Class reagents** (default **5**) — watches reagents for spells you actually know (Mage: Arcane Powder, Rune of Teleportation, Rune of Portals; Rogue: Flash Powder; Priest: Holy/Sacred Candle; Paladin: Symbol of Kings/Divinity; Shaman: Ankh; Druid: Rebirth seeds, Wild Berries, Wild Thornroot). You can toggle each reagent individually. With the WoW Forever perk **Reagent Economy** your spells need no vendor reagents, so nothing is watched or bought.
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

When you click **Navigate**, Closest Vendor sets your waypoint using the first available method (or your chosen priority from `/cvn nav`):

1. **TomTom** (Classic Era and WoW Forever)
2. **WaypointUI** (WoW Forever)
3. **Built-in map waypoint** (WoW Forever)
4. **Chat coordinates** (Classic Era without TomTom — Classic Era has no built-in waypoint API, so install TomTom if you want an arrow)

### When the closest vendor is on another map

If a vendor across the zone border is closer, **Choose a destination** shows two cards. **This map** keeps you in the current zone. **Closest** points to the nearer NPC. Each card shows the name, zone when known and straight-line distance. Click a card to replace your waypoint immediately or **Cancel** to keep it.

- Your **Preferred target** (`map` by default, or `distance` via `/cvn prefer distance`) decides which card comes first.
- Switch to **Navigate without asking** (`/cvn choice auto`) to drop the waypoint immediately using your preference, with a chat line and on-screen notification naming both choices.

---

## Settings profiles

Open **Profiles** between **Advanced** and **About**. The header shows your current profile. Your personal profile shows your character name and realm on Era, or your full name on WoW Forever. Saved assignments still distinguish rulesets. If names collide, the full saved key identifies the profile. Existing characters start with their previous settings and positions. New characters share **Default**. To keep future edits separate, use **Switch profile** to select your character, then **Copy From** if you want to start with the shared values.

**New** creates a profile with factory settings. **Existing Profiles** selects saved settings directly. Changes to a shared profile apply to all characters that use it when they next log in. Check buying preferences before visiting a merchant. A switch cancels pending questions and movement previews.

Learned locations stay on your account. Your reputation observations, hearthstone, profession history and debug log stay with your character. Temporary test settings never replace a profile.

## Automatic buying at merchants

Open **Restock** and select the **Ammo**, **Reagents** or **Supplies** tab. Use **Home** to turn warnings on or off. Supplies only warns you when stock runs low.

Choose **Buy** to approve the displayed order. **Cancel**, Escape and closing the merchant window dismiss the review. Ammo and reagents take turns when both ask first. If a different question is open, finish it first. Then reopen the merchant window for a new review.

- **Ammo buying (on by default, automatic):** At any merchant, while a bow, crossbow, or gun is equipped, Closest Vendor fills your quiver or ammo pouch with your chosen grade for arrows and bullets (`equipped`, `best`, or `cheapest`). It buys only what you can afford and reports requests in chat.
- **Reagent buying (off by default, asks first):** At any merchant selling your class reagents, Closest Vendor can top you up to your target count (default **20**), counting what is already in your bags, respecting gold and free ordinary-bag space, and reporting requests in chat. You can switch it to automatic (`/cvn reagentbuy auto`) or turn off individual reagents. You can select items when either buying or warnings are on. An unchecked item is excluded from both.

Both refill types require a known gold price and batch size. If the quote changes before you click **Buy**, reopen the vendor. In `best` mode, wait for matching grades to load. A request in chat shows the quoted cost. Check your bags to see what arrived.

The built-in route falls back to another method if the game rejects the pin. The demo restores the latest pin you set, including its tracking state.

---

## Status window

![Closest Vendor Status Window, One-Click Prompt, and Toast Notification](images/ui-showcase.jpg)

The status window is a lightweight, movable HUD that tracks your supplies and warnings at a glance.

- **Never empty:** Only appears when at least one row qualifies. Rows turn red with an **! Low** label when they hit their threshold. If the game cannot read a value, the row hides instead of showing `0`.
- **Visibility per group:** Rows belong to six groups — **Ammo, Reagents, Supplies, Bag space, Durability, Professions** — each set to **Only when low** (default), **Always**, or **Never** in **Appearance > Status window** or with `/cvn hud row <group> low|always|never`.
- **Routing** · The window expands to show every row without a scrollbar. Click a row to route directly to the closest eligible destination, even when alternatives exist. Preview rows cannot set waypoints. You can type in chat while the status window is visible.
- **Other vendors** · Click the borderless chevron at the right edge to compare the recommended seller and up to three alternatives. NorgannonDB can add localized titles such as Armorsmith. A missing title leaves the name unchanged. The recommended seller starts selected. Choose a row to move the highlight, then press **Set waypoint**. **Cancel** keeps your current destination.
- **Sound** · Open **Appearance → Sound**, choose a cue and channel, then press **Play**. Changing a selection in Settings is silent. Choose **Silent** for visual messages only. In **Appearance → Notices**, choose an example and press **Show sample** to see the selected style without a sound.
- **Notices** · Toasts can share one stack with your other addons that use LibThatThat. In **Appearance → Notices**, set the place, size and opacity for this addon only or for all compatible addons. The card shows the vendor, the distance and the reason. The chat line also shows the other choice.
- **Selling addons** · A compatible addon that sells, deletes or mails items can ask Closest Vendor first. Closest Vendor asks it to keep the reagents, equipped ammo, food, drink and pet food that you watch, and the ammo and reagents that it buys for you.
- **Theme** · In **Appearance → Theme**, choose a theme for the Closest Vendor windows, or share one theme with all compatible addons.
- **Display-only rows:** **Soul Shards** (Warlock), **Blinding Powder** (Rogue), and **Conjured Food / Conjured Water** (Mage) appear when **Reagents** is set to **Always**. They show counts only and cannot be clicked to route.
- **Move, lock & customize:** The title reads **Closest Vendor**. A separate **Preview** label identifies sample rows. Click the plain cog to open settings. Drag the title bar or Shift-drag anywhere on the window; lock it in **Appearance > Status window** or with `/cvn hud lock`. Size (`50–200%`), background opacity (`0–100%`, where `0` draws no background at all), text opacity and icon opacity (`0–100%`), and background color (pure black by default) are all adjustable.
- **OLED-friendly:** No border, no bright fixed fills, a pure black theme, and dimmable text and icons.

---

## Find a supply before you run low

Type `/cvn find <name or item link>` (for example, `/cvn find Moonberry Juice`) or use the **Find supplies** box at the bottom of the **Home** settings page. Press **Enter** or **Find** to run the search. The box clears after you search.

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
- **Self-Found** characters cannot use the auction house. When the game reports Self-Found, Closest Vendor never sends you to an auctioneer.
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

For edge cases, reputation and tier rules, ammo/reagent details, and bug-reporting instructions, see [FAQ & Troubleshooting](faq.md).
