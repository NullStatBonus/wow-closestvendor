# shared-presentation Specification

## Purpose
The local visual vocabulary shared with KeepThat: spacing, fonts, neutral ink, the red low state and native controls, without depending on another addon.

## Requirements

### Requirement: Local visual contract
The addon SHALL use the embedded LTT provider for all addon-owned presentation. The host SHALL keep only event handling, native anchors, movement and game decisions. A missing helper SHALL leave gameplay safe and offer a fresh attempt.

#### Scenario: Independent installation
- **WHEN** only this addon is installed
- **THEN** its UI loads and works without sibling addons or an external library

#### Scenario: Missing control API
- **WHEN** a preferred standard control or font object is unavailable
- **THEN** the supported fallback works or the unavailable action is explained without a dead control or Lua error

#### Scenario: Shared geometry
- **WHEN** an owned compact frame is laid out
- **THEN** spacing uses a 4-unit base, 8-unit compact padding, 12-unit content padding and 16-unit section gaps where applicable

#### Scenario: Font and ink roles
- **WHEN** owned text is drawn on black
- **THEN** compact supporting text uses GameFontHighlightSmall, body uses GameFontHighlight and headings use GameFontNormal with available fallbacks; primary/secondary ink approximate #DDDDDD/#AAAAAA while essential details remain readable

### Requirement: Meaningful color and readable content
The addon SHALL pair semantic color with visible text or a symbol, preserve configured colors and meanings, and use neutral titles except existing material item-quality names. Owned notices and explanations SHALL wrap or grow for long content, with complete action labels. It SHALL NOT globally reskin game or third-party frames.

#### Scenario: Long localized text
- **WHEN** a notice contains a long localized name and explanation
- **THEN** the essential recommendation and actions are fully readable without clipping

#### Scenario: Unavailable item icon
- **WHEN** item data or an icon is not cached
- **THEN** a safe fallback appears and the meaning remains readable

#### Scenario: Category distinction
- **WHEN** a KeepThat category or CV low state is displayed
- **THEN** its category or warning is named rather than inferred from an addon brand color

### Requirement: Independent visual dimming
Persistent custom surfaces SHALL default to pure black and support independent background and text/icon opacity. Background opacity zero SHALL draw no background, border, texture or accent fill. Text and icons SHALL follow their own opacity, including newly created elements. Native tooltip chrome is outside these custom-surface settings. Existing saved whole-toast opacity SHALL be migrated so effective brightness is preserved, without enabling a disabled feature.

#### Scenario: Background off
- **WHEN** background opacity is zero with any chosen color
- **THEN** no fill, border, texture or accent is drawn and text/icons retain their own opacity

#### Scenario: New elements
- **WHEN** text/icon opacity is reduced before a new row or toast is created
- **THEN** new and existing text/icons use the same configured opacity

#### Scenario: Upgrade
- **WHEN** an old saved appearance is loaded
- **THEN** configured colors, enabled states and effective opacity are preserved

### Requirement: Shared controls
Closest Vendor SHALL use the active compatible LibThatThat provider for supported controls.

#### Scenario: Shared controls on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the host uses the shared control without creating a duplicate Ace widget.

### Requirement: Owned questions
The addon SHALL present one LTT decision at a time. It SHALL identify both alternatives for a map choice. It SHALL reject dismissed, busy, superseded and stale answers. A purchase SHALL require a valid merchant, item, quantity, stock and price when accepted.
#### Scenario: Merchant changed
- **WHEN** a player answers an old question after a merchant or offer changes
- **THEN** no purchase occurs

#### Scenario: Competing requests
- **WHEN** another owner asks while a question is open
- **THEN** neither action runs from the conflict and no answer is replayed

### Requirement: Warnings wait for an open question
A warning that needs a question while another owner's question is open SHALL wait without being marked as handled, and SHALL be asked after that question closes if its condition still holds. A warning whose question cannot be shown SHALL NOT block other warnings.

#### Scenario: Warning during another question
- **WHEN** bags become full while a purchase question is open
- **THEN** the purchase question stays, and the sell question is asked after it closes if bags are still full

#### Scenario: Interface hidden
- **WHEN** the player hides the interface while a warning's question is open
- **THEN** the question closes without an answer, and is asked again after the interface returns if its condition still holds

### Requirement: Purchase questions take turns
When ammo and reagent buying both ask first at one merchant, the second question SHALL wait and SHALL be asked after the first is accepted or declined. Closing the merchant window SHALL drop a waiting question.

#### Scenario: Ammo declined
- **WHEN** a merchant sells both, both ask first, and the player declines the ammo question
- **THEN** the reagent question is asked with the merchant window still open

### Requirement: Item choice menu
When several items match `/cvn find`, the addon SHALL list them in a menu at the pointer, headed by its title.

#### Scenario: Several matches
- **WHEN** the player searches for text that matches several items
- **THEN** the titled list opens at the pointer, inside the screen

### Requirement: Consistent settings and window actions
ClosestVendor SHALL use the shared Close button for addon windows, explain Settings sections, and present Enable debug recording, Show debug report and Clear recording in order. Ammo controls SHALL require an equipped or carried bow, crossbow or gun. Ammo controls, warnings, status rows and buying SHALL work on every profile. Unavailable controls SHALL retain saved values.

#### Scenario: Review the controls
- **WHEN** a player opens Advanced and inspects Debug
- **THEN** the recording toggle precedes report and clear actions
- **AND** closing Settings leaves the selected profile intact

#### Scenario: Ammo on a personal profile
- **WHEN** a character on a personal profile has a bow equipped and arrows at or below the threshold
- **THEN** the ammo warning is requested

### Requirement: Settings diagnostics and command reference
Closest Vendor SHALL present Recording, Debug report and Clear with separate instructions. About SHALL show version, purpose, a getting started tip and library status in one column. CLI SHALL list chat commands separately.

#### Scenario: Inspect loaded versions
- **WHEN** a player opens About with the bundled provider
- **THEN** each library shows embedded and active versions and status without a separate expansion action
- **AND** choosing CLI and returning to About retains the active profile

### Requirement: Popups match the settings window
Menus and confirmations inside settings, the item menu, and waypoint and purchase questions SHALL use a pure black background. The destination choice, the vendor list, and the debug report SHALL also use a pure black background.

#### Scenario: Purchase question opens
- **WHEN** a merchant sells ammo and the addon asks before it buys
- **THEN** the question has the same black background as the settings window
