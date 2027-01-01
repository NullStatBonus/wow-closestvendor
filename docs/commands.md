# Closest Vendor — Commands & Settings

![Closest Vendor — Always routed to the nearest vendor for your immediate need](images/hero-banner.jpg)

**[Overview](../README.md)** · **[Player Guide](guide.md)** · **Commands & Settings** · **[FAQ & Troubleshooting](faq.md)** · **[Changelog](../CHANGELOG.md)**

---

Every Closest Vendor setting can be changed from the in-game settings window (`/cvn`) or with slash commands (`/cvn` or `/closestvendor`). Both edit the active profile immediately. Manage profiles in Settings.

## Everyday commands

| Command | What it does |
|---|---|
| `/cvn` | Opens the settings window (Home) |
| `/cvn demo` | Runs a safe interactive tour (restores your waypoint afterward) |
| `/cvn find Moonberry Juice` | Lists the closest known sellers of a food, drink, pet food, or reagent |
| `/cvn status` | Shows the current state in chat |
| `/cvn help` | Lists the commands, the same list as **About > CLI** |
| `/cvn nav tomtom` | Picks your preferred waypoint method (`auto`, `tomtom`, `waypointui`, `native`) |
| `/cvn hud lock` / `unlock` | Locks or unlocks dragging the status window |
| `/cvn hud reset` | Moves the status window back to its default position |
| `/cvn ah on` / `off` | Allows status-window clicks to route to a closer auctioneer |
| `/cvn debug on` → `/cvn log` | Records diagnostics and opens a copyable bug report |

---

## Commands

```
/cvn settings appearance
/cvn status
/cvn help appearance
/cvn get bags.threshold
/cvn set appearance.notification-style toast
/cvn demo
/cvn preview hud
/cvn find Moonberry Juice
/cvn
/cvn config
/cvn bags 4
/cvn bags off
/cvn bags on
/cvn dur 30
/cvn dur off
/cvn dur on
/cvn supplies off
/cvn supplies on
/cvn ammo 300
/cvn ammo off
/cvn ammo on
/cvn reagents off
/cvn reagents on
/cvn reagent 8
/cvn reagents
/cvn reagent off arcane powder
/cvn reagent on arcane powder
/cvn trade 25
/cvn trade off
/cvn trade on
/cvn food 8
/cvn food off
/cvn food on
/cvn water 8
/cvn water off
/cvn water on
/cvn petfood 8
/cvn petfood off
/cvn petfood on
/cvn test sell
/cvn test repair
/cvn test arrows
/cvn test bullets
/cvn test reagent
/cvn test food
/cvn test water
/cvn test petfood
/cvn test trainer
/cvn test remind
/cvn debug on
/cvn debug off
/cvn log
/cvn log clear
/cvn testsettings on
/cvn testsettings off
/cvn choice auto
/cvn choice ask
/cvn prefer distance
/cvn prefer map
/cvn notice off
/cvn notice on
/cvn buy off
/cvn buy ask
/cvn reagentbuy on
/cvn reagentbuy auto
/cvn reagentbuy 40
/cvn arrows best
/cvn bullets cheapest
/cvn hud lock
/cvn hud unlock
/cvn hud reset
/cvn hud scale 150
/cvn hud opacity 0
/cvn hud textopacity 60
/cvn hud color #101820
/cvn hud color black
/cvn hud row bags always
/cvn nav native
/cvn anchor hearth
/cvn anchor last
/cvn ah on
/cvn ah off
```

### General & search

- `/cvn` or `/cvn config` opens the settings window on Home. `/closestvendor` works identically to `/cvn`.
- `/cvn settings [page]` opens a specific settings page (`home`, `restock`, `ammo`, `reagents`, `supplies`, `navigation`, `appearance`, `sound`, `advanced`, `profiles`, `about`, `notifications`, or `status-window`). Page names are case-insensitive.
- `/cvn status` shows the current state, your settings and which status-window row groups you customized.
- `/cvn help` prints the same list as **About > CLI**. `/cvn help <topic>` prints the other commands of a topic: `appearance`, `hud`, `bags`, `ammo`, `reagents`, `supplies`, `navigation` or `diagnostics`.
- `/cvn find <item link or name>` shows the nearest known sellers of a food, drink, pet food, or class reagent item. Pick one to set a waypoint.

### Thresholds & warnings

- `/cvn bags <slots>` sets the free bag-slot threshold (0 to 200). Use `/cvn bags on|off` to toggle.
- `/cvn dur <percent>` sets the lowest-item durability threshold (1 to 100). Use `/cvn dur on|off` to toggle.
- `/cvn ammo <count>` sets the equipped ammo threshold (0 to 2000). Use `/cvn ammo on|off` to toggle.
- `/cvn trade <points>` sets how close to your profession cap to warn (0 to 300). Use `/cvn trade on|off` to toggle.
- `/cvn reagent <count>` sets the threshold for all class reagents (1 to 40). Use `/cvn reagents on|off` to toggle all reagent warnings.
- `/cvn reagents` lists your class's reagents and whether each is enabled.
- `/cvn reagent on|off <name>` toggles a single reagent (accepts English or your client's localized item name, case-insensitive).
- `/cvn food <count>` sets the food threshold (1 to 40). Use `/cvn food on|off` to toggle.
- `/cvn water <count>` sets the water threshold (1 to 40). Use `/cvn water on|off` to toggle.
- `/cvn petfood <count>` sets the pet food threshold (1 to 40). Use `/cvn petfood on|off` to toggle.
- `/cvn supplies on|off` toggles food, water, pet food, and healthstone warnings together. The warlock Healthstone reminder has its own switch on the Supplies settings page.

### Navigation & notifications

- `/cvn nav [auto|tomtom|waypointui|native]` views or picks your preferred waypoint method. `auto` (default) tries TomTom, then WaypointUI, then the built-in map pin, then chat. If your chosen method is unavailable, it falls back to that order.
- `/cvn choice ask|auto` controls what happens when the closest vendor is on another map. `ask` (default) lets you pick between your map and the closest vendor; `auto` sets the waypoint immediately using your `prefer` setting.
- `/cvn prefer map|distance` sets whether your current map (`map`, default) or straight-line distance (`distance`) comes first in prompts and `auto` mode.
- `/cvn notice on|off` toggles on-screen notifications and notification sounds (`on` by default). Chat messages always print.
- `/cvn sound [name]` views or selects the notification sound (`whisper`, `ping`, `invite`, `ready`, `none`, or any LibSharedMedia sound name, case-insensitive) and previews it.
- `/cvn anchor hearth|last` chooses where status-window clicks search from inside a dungeon or raid (`hearth` is default; `last` uses your last outdoor position).
- `/cvn ah on|off` lets status-window clicks route to an auctioneer when closer than a vendor (`off` by default; never for Self-Found characters).

The demo keeps the latest map pin you set. If the game rejects a native pin, the addon tries the next route method.

### Merchant buying

Both ammo and reagent requests require a known gold-only price and batch size. A changed quote cancels confirmation. Chat shows requested quantities and quoted prices. Check your bags for delivery. In `best` mode, matching ammo grades must load before selection.

- `/cvn buy on|off` toggles automatic ammo buying at merchants.
- `/cvn buy ask|auto` chooses whether ammo buying asks first (`ask`) or buys immediately (`auto`, default).
- `/cvn arrows equipped|best|cheapest` and `/cvn bullets equipped|best|cheapest` pick which ammo grade to buy (`equipped` is default).
- `/cvn reagentbuy on|off` toggles reagent restocking at merchants (`off` by default).
- `/cvn reagentbuy ask|auto` chooses whether reagent buying asks first (`ask`, default) or buys immediately (`auto`).
- `/cvn reagentbuy <count>` sets how many of each class reagent to carry (0-100, default 20; `0` buys none).

### Status window

- `/cvn hud lock` / `/cvn hud unlock` prevents or allows dragging the status window.
- `/cvn hud reset` returns the status window to its default position.
- `/cvn hud scale <percent>` sets window scale (25-250, default 100).
- `/cvn hud opacity <percent>` sets background opacity (0-100, default 100; `0` draws no background).
- `/cvn hud textopacity <percent>` sets text and icon opacity together (0-100, default 100).
- `/cvn hud color` opens the game color picker. `/cvn hud color <#rrggbb>` sets an exact hex color; `/cvn hud color black` or `reset` returns to the default, which follows the theme.
- `/cvn hud row <group> low|always|never` controls when a group of rows appears (`ammo`, `reagents`, `supplies`, `bags`, `durability`, or `professions`). Example: `/cvn hud row professions always`.

### Settings keys (`/cvn get` & `/cvn set`)

`/cvn get` lists every setting as `key = value`. `/cvn get <key>` prints one of these lines. `/cvn set <key> <value>` changes the setting and prints the same line. A wrong value changes nothing, and chat names the values that fit.

| Key | Valid values | Default |
|---|---|---|
| `bags.threshold` | Whole numbers `0`–`200` | `2` |
| `appearance.notification-style` | `toast`, `warning` | `toast` |
| `appearance.hud.background-opacity` | Whole numbers `0`–`100` | `100` |
| `appearance.hud.text-opacity` (text and icons together) | Whole numbers `0`–`100` | `100` |
| `appearance.hud.icon-opacity` | Whole numbers `0`–`100` | `100` |
| `appearance.hud.scale` | Whole numbers `25`–`250` | `100` |
| `appearance.hud.locked` | `on` or `off` | `off` |
| `appearance.toast.background-opacity` | Whole numbers `0`–`100` | `100` |
| `appearance.toast.text-opacity` | Whole numbers `0`–`100` | `100` |
| `appearance.toast.scale` | Whole numbers `25`–`250` | `100` |

The `appearance.toast.*` keys change the notices that you see now. When Closest Vendor shares the look of all compatible addons, they change the notices of all of them, and the answer to `/cvn set` says so.

Example:

```text
/cvn set appearance.hud.background-opacity 60
```

### Debug, previews & tester commands

- `/cvn debug on` / `off` toggles diagnostic recording.
- `/cvn log` opens a copyable diagnostic report window (contains no character name). `/cvn log clear` asks first and then clears the recording. Your settings and learned places stay. See [Reporting a problem](faq.md#reporting-a-problem) for step-by-step instructions.
- `/cvn demo` runs a live 5-second-per-step tour using your real vendor data, waypoint method, and notification style (with sample rows in the status window). When it finishes, your previous waypoint is restored and none of your settings change.
- `/cvn preview notice|hud|prompt` displays a single safe sample for 10 seconds without buying anything or changing waypoints.
- `/cvn test sell|repair|arrows|bullets|reagent|food|water|petfood|trainer|remind` triggers a live prompt or reminder immediately (accepting a prompt sets a real waypoint; opening any vendor clears it).
- `/cvn testsettings on|off` *(for testers)* temporarily sets your own settings and window positions aside to test with clean defaults, then restores them exactly on `off`. (With CheckThat installed, test runs manage this automatically.)

---

## Settings window

Type `/cvn`, click the cog beside **Closest Vendor** on the status window, or open **Options > AddOns > Closest Vendor**. Settings and window positions follow the **active profile**, while learned vendors, trainers, and auctioneers are shared **across your account**.

- **Home:** Main switches and thresholds for Bags, Durability, Professions, Ammo, Reagents, and Supplies; cross-map behavior (**Ask which one** / **Navigate without asking**) and **Preferred target**; **Show notices on screen**; and the **Find supplies** search box. Press **Enter** or **Find** to search once.
- **Restock** has tabs for **Ammo** (threshold, auto-buy, ask before buying, arrow/bullet grade), **Reagents** (threshold, per-reagent toggles, reagent buying toggle/ask/target count), and **Supplies** (per-item toggles and sliders 1–40 for food, water, pet food, plus the warlock Healthstone reminder). Controls that do not apply to your class are greyed out with a tooltip explaining why.
- **Navigation:** Waypoint provider priority, dungeon/raid anchor (`Hearthstone` vs `Last position outside`), and Auction house routing.
- **Appearance** has four tabs.
  - **Theme** · Choose the theme, opacity, size and color of the Closest Vendor windows. New players start with **Classic**. A profile from an older version keeps **Black**. Apply it to this addon only, or share one theme with all compatible addons. The status window follows the theme, but keeps its own size and opacity. A background color that you set there wins over the theme. Black follows the theme.
  - **Notices** · Choose **Toast** for a card in the shared stack, or **Warning** for centered game text. For Toast, set the place, size and opacity for this addon only or for all compatible addons. `/cvn settings notifications` opens this tab.
  - **Status window:** **Show sample**, **Size**, **Background color**, **Background opacity**, **Text opacity**, **Icon opacity**, **Lock position**, **Move**, **Reset position** and **Default look**. **Row visibility** has per-group dropdowns (`Only when low`, `Always`, `Never`).
  - **Sound** · Choose Whisper ping (default), Minimap ping, Group invite, Ready check, Silent or a LibSharedMedia sound. Press **Play** to hear it. **Silent** corresponds to `/cvn sound none`. **Notices → Show sample** demonstrates the selected style without sound.
  - **Volume channel** · Choose Master, Sound effects, Music, Ambience or Dialog. This profile setting applies to built-in and sound-pack cues. The default uses the game’s normal sound effects route. Master can play when sound effects are muted. Selecting a channel never plays a cue.
  - **Other vendors** · Click a row to route directly. Only the borderless chevron on the right opens the comparison list. The recommended vendor starts selected. NorgannonDB supplies optional titles. Press **Set waypoint** to confirm or **Cancel** to leave your route unchanged.
- **Profiles** · Open `/cvn settings profiles`. The header names the active profile. If Profiles cannot load, the page explains why and hides editing controls. **Switch profile** moves between your character and shared Default. From a named profile it returns to your character.
  - **New** · Enter a unique name of 1–50 characters and press **Okay** or Enter. The new profile starts with addon defaults. Avoid vertical bars, control characters, reserved names and the character separator (a hyphen surrounded by spaces).
  - **Existing Profiles** · Use another saved profile without copying it. Characters using that profile share future edits.
  - **Copy From** · Replace the active settings with a separate copy. The source stays unchanged.
  - **Reset Profile** · Restore the active profile to addon defaults for every character using it.
  - **Delete a Profile** · Remove an unused named profile. Default, personal profiles and assigned profiles are protected.
  - Switching, resetting, copying and deleting each ask once. Test settings lock these actions and profile creation.
- **Advanced & About.** Open `/cvn settings about` to compare embedded and active library versions. The **CLI** tab lists chat commands. Under **Advanced**, use **Recording** to capture a problem, **Debug report** to copy a summary and **Clear** to discard recorded events after confirmation.

**Moving windows:** Clicking **Move** shows a placeholder with **Done** (saves) and **Cancel** / Escape (restores the original spot). You can also drag an unlocked status window directly by its title bar or Shift-drag a row. Moving a row keeps the current waypoint.
