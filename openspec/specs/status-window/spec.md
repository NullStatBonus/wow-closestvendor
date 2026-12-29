# status-window Specification

## Purpose
Describes the movable status window that shows ammo, reagents, bag space, durability and professions, its per-group visibility modes, click-to-navigate rows, and its OLED-safe appearance settings.

## Requirements

### Requirement: Rows
The status window SHALL show one line per tracked item that applies to the player: ammo (arrows or bullets) when the player uses a ranged weapon, each watched class reagent, bag space, durability, and each known profession below its cap. A value the game cannot read SHALL hide its row and never show as zero. Each line SHALL show the item name and its count or value.

#### Scenario: One line per item
- **WHEN** a mage with two watched reagents has the window showing everything
- **THEN** there is a line each for bag space, durability, and the two reagents, and none for ammo

#### Scenario: Unreadable value
- **WHEN** a value cannot be read
- **THEN** its row is not shown

#### Scenario: Low is marked
- **WHEN** a row's value is at or past its trigger threshold
- **THEN** the row is visibly marked as low, using the same threshold as the warning for that item

### Requirement: Row visibility modes
Each row group SHALL have a mode: `low` (its rows shown only while low), `always` or `never`, default `low`, and every row SHALL follow the mode of its group. The window SHALL be shown only while at least one row qualifies under its mode; with nothing to show, no window appears.

#### Scenario: Only low rows
- **WHEN** ammo is low, bags are not, and both are in mode `low`
- **THEN** the window shows the ammo row only

#### Scenario: Mixed modes
- **WHEN** durability is `always`, reagents are `low` and not low, and bags are `never`
- **THEN** the window shows the durability row only

#### Scenario: Nothing to show
- **WHEN** no row qualifies
- **THEN** the window is hidden

#### Scenario: Rows that do not apply to the class
- **WHEN** the Status window settings page is shown for a class without ammo, or for a class with neither class reagents nor display-only items
- **THEN** it still lists the Ammo and Reagents rows, the one that does not apply greyed out with a tooltip saying why ("Your class does not use ammo." or "Your class does not use reagents."), and changing it is impossible and never writes a mode

#### Scenario: Window refreshes
- **WHEN** bags, gear, skills or spells change
- **THEN** the rows are recomputed once after a short delay, not once per event

### Requirement: Row groups
Every row SHALL belong to one of six groups, keyed `ammo`, `reagents` (each class reagent and display-only item), `supplies` (the food, water and pet food rows), `bags`, `durability` and `professions` (each profession row). A saved mode under any other key SHALL be ignored.

#### Scenario: One mode for every profession
- **WHEN** the character has Mining near its cap and Cooking far from it, and Professions is `always`
- **THEN** both profession rows are shown; with Professions `low` only Mining is shown, and with `never` neither

#### Scenario: Stale per-row keys
- **WHEN** the saved row modes hold `prof:Mining = always` from an earlier build
- **THEN** it is ignored and the Professions group keeps its own mode

### Requirement: Display-only items
The addon SHALL track Soul Shards (Warlock), Blinding Powder (Rogue), Conjured Food and Conjured Water (Mage; each summing the counts of every rank's item) as rows that cannot be routed to. They SHALL belong to the Reagents group and SHALL never be low, so they are shown only while Reagents is `always` (hidden at `low` and `never`). They SHALL show only to the class that uses them and who knows the spell that needs or makes them, and a click on one SHALL do nothing.

#### Scenario: Soul shards default hidden
- **WHEN** a warlock has not changed any setting
- **THEN** no soul shard row is shown

#### Scenario: Shown with Reagents always
- **WHEN** a warlock sets Reagents to `always`
- **THEN** the soul shard row is shown, never marked low

#### Scenario: Conjured items are summed
- **WHEN** a mage holds 3 Conjured Water and 10 Conjured Spring Water and the row is shown
- **THEN** the row shows 13

#### Scenario: Click does nothing
- **WHEN** the player clicks a display-only row
- **THEN** no waypoint is set and no question is shown

### Requirement: Click a row to navigate
A routable row SHALL immediately pin the closest eligible target by map preference, including in combat, in Ask mode and when alternatives exist. A successful pin SHALL explain why, close any other question and count as handling the warning. With no known vendor, the addon SHALL say so in chat.

#### Scenario: Pin without asking
- **WHEN** the choice mode is `ask` and the player clicks an arrows row with multiple destinations
- **THEN** the closest arrow vendor is pinned and no question is shown

#### Scenario: In combat
- **WHEN** the player clicks a routable row in combat
- **THEN** the pin is set

#### Scenario: Notice says why
- **WHEN** a row click pins a vendor
- **THEN** chat and the on-screen message read "Navigating to <vendor> (<zone>, N yards) <reason>."

#### Scenario: No known vendor
- **WHEN** no vendor is known for the clicked item
- **THEN** chat says so and nothing is pinned

#### Scenario: Another trigger's pin is kept
- **WHEN** a pin was set by a click and a different trigger later clears
- **THEN** the clicked pin stays until a merchant window opens or the condition resolves

### Requirement: Moving and locking
The window SHALL move when the title is dragged, or when Shift is held and the window is dragged anywhere. It SHALL stay on screen. The position SHALL be saved and restored. A "Lock position" setting SHALL block all moving, Shift-drag included, and SHALL be the first control in Appearance's Status window section.

#### Scenario: Drag the title
- **WHEN** the window is unlocked and the player drags the title
- **THEN** the window moves and the position is saved

#### Scenario: Shift-drag
- **WHEN** the window is unlocked and the player holds Shift and drags a row
- **THEN** the window moves

#### Scenario: Locked
- **WHEN** the window is locked
- **THEN** neither dragging the title nor Shift-drag moves it

#### Scenario: Reset
- **WHEN** the player runs `/cvn hud reset`
- **THEN** the window returns to its default position

### Requirement: Cog button
The window SHALL have the shared gear button of LibThatThat, 24 by 24, 4 from the top right corner and without a box, that opens the Closest Vendor settings page. With a provider that has no shared gear, the window SHALL keep a cog button of its own. If the page cannot be opened, the addon SHALL say so in chat.

#### Scenario: Open settings
- **WHEN** the player clicks the cog
- **THEN** the Closest Vendor settings page opens

### Requirement: Appearance settings and commands
The addon SHALL provide size (25 to 250 percent), background opacity, text opacity and icon opacity (each 0 to 100 percent, default 100) and background color (default: the theme color) settings for the window, and the commands `/cvn hud lock`, `/cvn hud unlock`, `/cvn hud reset`, `/cvn hud scale <25-250>`, `/cvn hud opacity <0-100>`, `/cvn hud textopacity <0-100>` (text and icons together), `/cvn hud color <#rrggbb|black|reset>` and `/cvn hud row <group> low/always/never`.

#### Scenario: Scale
- **WHEN** the player runs `/cvn hud scale 150`
- **THEN** the window is 1.5 times its normal size

#### Scenario: Out of range refused
- **WHEN** the player runs `/cvn hud opacity 101` or `/cvn hud textopacity 101`
- **THEN** the setting is unchanged and the reply gives the allowed range

#### Scenario: Saved values put right
- **WHEN** saved settings hold an opacity outside its range or a color that is not six hex digits
- **THEN** the opacity is held to its range and the color is black

#### Scenario: Row mode by command
- **WHEN** the player runs `/cvn hud row professions always`
- **THEN** the Professions group's mode is `always` and `/cvn` reports it

#### Scenario: A single item is not a group
- **WHEN** the player runs `/cvn hud row arcane powder always`
- **THEN** nothing changes and chat names the five groups

### Requirement: OLED-safe appearance
The window SHALL default to the background color of the theme, SHALL draw no border and no bright fixed fill, and SHALL mark a low row with red row text, a red warning symbol and a visible low label; rows that are not low use neutral text. At background opacity 0 it SHALL draw nothing behind the text (no fill, border or texture), whatever the color.

#### Scenario: Background off
- **WHEN** the background opacity is 0, with any color
- **THEN** only the title, the cog and the row text are drawn

#### Scenario: Dimmed text
- **WHEN** the text opacity is 40
- **THEN** the title and every row are drawn at 40 percent, and the cog, the row arrows and the background keep their own opacity

#### Scenario: Default color
- **WHEN** the player never chose a color, or the saved one is not a color
- **THEN** the background has the theme color, and pure black with the Black theme

### Requirement: Separate text and icon opacity
Text opacity SHALL apply to the title and every row. Icon opacity SHALL apply to the cog and the row arrows. Both SHALL include rows added later and SHALL NOT change the background. An old joint value SHALL fill both, and `/cvn hud textopacity` and `appearance.hud.text-opacity` SHALL still set both.

#### Scenario: Old joint value
- **WHEN** a profile from before 1.18 has text and icon opacity 65
- **THEN** text opacity and icon opacity are both 65

#### Scenario: Default look
- **WHEN** the player presses Default look
- **THEN** size, color and each opacity are those of a new player, and place, lock and row choices stay

### Requirement: Background color choice
The background color SHALL be chosen with a swatch in the settings page that shows the current color and opens the game's color picker, any color allowed, where the picker exists. `/cvn hud color` with no color SHALL open the game's color picker (or say in chat that there is none), and `/cvn hud color <#rrggbb|black|reset>` SHALL set it everywhere and is the way back to black.

#### Scenario: Color picker
- **WHEN** the game has a color picker and the player clicks the swatch and picks a color
- **THEN** the background takes that color live, the swatch shows the saved color, and Cancel restores the starting color

#### Scenario: No color picker
- **WHEN** the game has no color picker or no settings button
- **THEN** no swatch is shown (no dead control), nothing errors, and `/cvn hud color` still sets and resets the color

#### Scenario: Command opens the picker
- **WHEN** the player types `/cvn hud color` with no color
- **THEN** the game's color picker opens at the saved color and a pick is saved, or, where the game has no picker, chat says so and names `/cvn hud color #rrggbb`

#### Scenario: Swatch missing is explained
- **WHEN** the swatch cannot be built
- **THEN** the debug log and the report say which of the color picker, the page layout, `layout.AddInitializer` or `CreateSettingsButtonInitializer` is missing, and the report says whether the picker and settings button exist

### Requirement: Demo
The addon SHALL accept and document `/cvn demo` in help and README as the real routing tour defined in visual-preview. While it runs, the status window SHALL show representative made-up rows, including supplies and at least one low row. When the tour ends, current live rows SHALL return. Sample counts, modes and settings SHALL never persist. Legacy integration `test` commands SHALL retain their separate documented behavior.

#### Scenario: Demo shows and restores
- **WHEN** `/cvn demo` runs
- **THEN** made-up rows show and when the tour ends current live HUD state returns

#### Scenario: Demo does not save
- **WHEN** a demo has finished
- **THEN** saved settings are unchanged

#### Scenario: Repeat
- **WHEN** demo is run during an existing demo
- **THEN** new rows replace old ones and the newer tour runs

#### Scenario: Demo covers supplies
- **WHEN** demo runs
- **THEN** the made-up rows include supplies, and the tour routes to a food seller and to water or pet food when the class uses them

#### Scenario: Existing route
- **WHEN** a real waypoint exists before a demo
- **THEN** the tour may replace it while running and restores it when the tour ends

### Requirement: Supply rows
The status window SHALL have a sixth row group, Supplies, listed after Reagents on the settings page, with one mode dropdown (`low`, `always`, `never`, default `low`) and `/cvn hud row supplies low|always|never`. It SHALL hold a Food row for every class, a Water row for classes that use mana, and a Pet food row for a hunter whose pet's family is known. Each row SHALL show the count of matching items in the bags.

#### Scenario: Water for a warrior
- **WHEN** a warrior's Supplies group is `always`
- **THEN** there is a Food row and no Water row

#### Scenario: Pet food without a pet
- **WHEN** a hunter has no pet out and Supplies is `always`
- **THEN** there is no Pet food row

#### Scenario: Next to the conjured rows
- **WHEN** a mage has Reagents set to `always` and Supplies set to `always`
- **THEN** the window shows the Conjured Food and Conjured Water rows and the Food and Water rows

### Requirement: Supply rows follow the warnings
A supply row SHALL be marked low by the same test as the warning for that item, including the Supplies switch and its own switch. A count the game cannot read SHALL hide its row, and a group set to `never` SHALL not read the bags. Clicking a supply row SHALL pin the nearest seller of that item without a question.

#### Scenario: Low food shown
- **WHEN** a warrior has 3 food items and Supplies is `low`
- **THEN** the window shows a Food row marked low

#### Scenario: Not low and mode low
- **WHEN** the warrior has 20 food items and Supplies is `low`
- **THEN** no Food row is shown

#### Scenario: Row follows the warning
- **WHEN** food is switched off
- **THEN** no supply row is marked low

#### Scenario: Never reads
- **WHEN** the Supplies group is `never`
- **THEN** the bags are not read for it

#### Scenario: Click a supply row
- **WHEN** the player clicks the Water row
- **THEN** the nearest water seller is pinned with no question; with no known seller, chat says so

### Requirement: Setting a group's mode
The Status window settings page SHALL list one mode dropdown per group in the order Ammo, Reagents, Supplies, Bag space, Durability, Professions, and `/cvn hud row <ammo|reagents|supplies|professions|bags|durability> low/always/never` SHALL set a group's mode.

#### Scenario: Dropdown order
- **WHEN** the player opens the Status window settings
- **THEN** the six mode dropdowns are listed as Ammo, Reagents, Supplies, Bag space, Durability, Professions

#### Scenario: Command sets a mode
- **WHEN** the player runs `/cvn hud row bags always`
- **THEN** the Bag space group is `always` and its dropdown shows it

### Requirement: Move mode
The addon SHALL also provide transactional Move mode under visual-preview: Done saves, Cancel or Escape restores the starting position without writes, and a locked window cannot enter movement until explicitly unlocked. Title and Shift-drag outside Move mode SHALL keep their immediate-save behavior.

#### Scenario: Done saves
- **WHEN** the player moves the window in Move mode and presses Done
- **THEN** the new position is saved

#### Scenario: Cancel restores
- **WHEN** the player moves the window in Move mode and presses Cancel or Escape
- **THEN** the window returns to where it started and nothing is saved

#### Scenario: Locked window
- **WHEN** the window is locked and the player chooses Move
- **THEN** Move mode does not start until the window is unlocked

### Requirement: Demo row click
Preview rows SHALL be inert in the shared tracker.

#### Scenario: Demo row click
- **WHEN** the player clicks a preview row
- **THEN** navigation and merchant state stay unchanged

### Requirement: A click keeps the warning it closes
When a row click or a seller choice closes a warning's open question, or replaces a warning trip that is active, that warning SHALL NOT be lost or left blocking. When the click made its own condition the handled request, the closed warning SHALL be asked again after the clicked trip resolves, if its condition still holds. Otherwise it SHALL be asked again at the next check. While a clicked trip is active, a higher warning SHALL NOT replace it.

#### Scenario: Click a low row while a higher question is open
- **WHEN** the repair question is open, the player clicks the low Arcane Powder row, and then opens a merchant
- **THEN** no repair question is shown during the reagent trip, and the repair question is asked after the merchant window opens if gear is still worn

#### Scenario: Click a row that is not low
- **WHEN** the repair question is open and the player clicks the food row while food is not low
- **THEN** the food vendor is pinned, the repair question closes, and it is asked again at the next check

#### Scenario: Lower warnings are not blocked
- **WHEN** the player clicks a row that is not low while a repair question is open, and then answers No to the repair question when it is asked again
- **THEN** the next low warning is asked as usual

### Requirement: Compare destinations
The status window SHALL expand to fit all rows without a scrollbar. The LTT status list SHALL use the outline style for its right-aligned arrows. Closest Vendor SHALL separate alternative selection from waypoint placement. The status window and vendor list SHALL leave keyboard input available to chat and text fields unless the player deliberately focuses a row.

#### Scenario: Compare destinations on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the current waypoint remains unchanged until confirmation.

### Requirement: Status window heading
The live heading SHALL show only Closest Vendor. A separate Preview label SHALL appear only when previewing. The settings cog SHALL follow icon opacity without a fill or border of its own.

#### Scenario: Scale a visible status window
- **WHEN** a player changes the window scale between 50, 100 and 200 percent with a visible background
- **THEN** the cog stays clear of the heading, shows a Settings tooltip and opens settings
- **AND** the live row width stays constant in local units

### Requirement: Status window stays in one piece
The status window SHALL draw all of its parts as one piece beside other addon windows and SHALL come forward when the player clicks it.

#### Scenario: Another addon overlaps
- **WHEN** a frame of another addon on the same layer overlaps the status window
- **THEN** no art of that addon shows between the background and the rows
