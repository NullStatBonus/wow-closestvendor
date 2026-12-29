## ADDED Requirements

### Requirement: Status window stays in one piece
The status window SHALL draw all of its parts as one piece beside other addon windows and SHALL come forward when the player clicks it.

#### Scenario: Another addon overlaps
- **WHEN** a frame of another addon on the same layer overlaps the status window
- **THEN** no art of that addon shows between the background and the rows

### Requirement: Separate text and icon opacity
Text opacity SHALL apply to the title and every row. Icon opacity SHALL apply to the cog and the row arrows. Both SHALL include rows added later and SHALL NOT change the background. An old joint value SHALL fill both, and `/cvn hud textopacity` and `appearance.hud.text-opacity` SHALL still set both.

#### Scenario: Old joint value
- **WHEN** a profile from before 1.18 has text and icon opacity 65
- **THEN** text opacity and icon opacity are both 65

#### Scenario: Default look
- **WHEN** the player presses Default look
- **THEN** size, color and each opacity are those of a new player, and place, lock and row choices stay

## MODIFIED Requirements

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
