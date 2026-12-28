# settings-interaction Specification

## Purpose
How the settings window is organized and behaves: the six-page AceConfig tree, page context, control sizing and saved-setting safety.

## Requirements

### Requirement: Settings landmarks
The LTT settings window SHALL list Home, Restock, Navigation, Appearance, Advanced, Profiles and About in that order. Restock SHALL contain Ammo, Reagents and Supplies. Appearance SHALL contain Notifications, Status window and Sound. Home SHALL emphasize feature choices. Advanced SHALL show diagnostics, Profiles SHALL manage settings scope and About SHALL show version and purpose. All existing controls SHALL remain reachable.

#### Scenario: Common landmarks
- **WHEN** the settings UI opens
- **THEN** Home, Appearance, Sound, Advanced, Profiles and About are reachable alongside feature-specific pages

#### Scenario: Feature retention
- **WHEN** a player uses an existing feature page after upgrading
- **THEN** its settings remain reachable and retain their gameplay effect

#### Scenario: AceConfig and domain content
- **WHEN** settings are reorganized
- **THEN** AceConfig supplies option definitions and LTT draws each page. The game lists launchers where supported. Appearance keeps a recognizable Status window section with Lock position first and old entry points resolve to an equivalent destination

#### Scenario: Game options registration unavailable
- **WHEN** native Settings or game-options registration APIs are missing
- **THEN** the shared settings window remains accessible through settings commands and the HUD cog without errors

### Requirement: Settings scope and immediate parity
The title SHALL show only Closest Vendor, without scope suffixes. The header SHALL identify the active profile below the title. Advanced SHALL distinguish profile settings from account-wide learned places. UI and slash setters SHALL share validation and refresh, applying valid changes without reload. A supported scope switch SHALL explain its effect, preserve both profiles and never silently copy or reset data.

#### Scenario: UI and CLI agree
- **WHEN** a public setting is changed by slash command while its page is open
- **THEN** the effective value and page agree and live visuals refresh without reload

#### Scenario: Two characters
- **WHEN** a setting changes on one character
- **THEN** the existing account/profile or character scoping rules are preserved after relog

#### Scenario: Scope switch
- **WHEN** a player selects a different supported profile scope
- **THEN** the effect is explained and switching back restores prior profile values

### Requirement: Page help
Every settings page SHALL have one help sentence of at most 100 characters below its title, and its body SHALL NOT repeat it.

#### Scenario: Page opened
- **WHEN** the player opens a settings page
- **THEN** one short sentence says what the page is for

### Requirement: Safe settings actions
Unsupported features SHALL NOT gain inert controls. Irreversible data-clearing UI actions SHALL require explicit confirmation; changing appearance SHALL NOT clear gameplay data.

#### Scenario: Clear recording
- **WHEN** the player presses Clear recording
- **THEN** nothing is cleared before the player confirms

### Requirement: Consistent control vocabulary
Applicable controls SHALL use the names and order of LibThatThat's settings standard: Show sample, Size, Background color, Background opacity, Text opacity, Icon opacity, Lock position, Move, Reset position and Default look, and Record debug information and Show debug report. Dependent controls SHALL retain their values while disabled and explain the enabling prerequisite only while disabled.

#### Scenario: Disabled dependency
- **WHEN** a feature is off and its appearance controls are shown
- **THEN** the saved values remain visible with an explanation and cannot be accidentally overwritten

#### Scenario: Reset scope
- **WHEN** Reset position is used
- **THEN** only position resets and colors, scale, opacity, thresholds and profile data remain unchanged

### Requirement: Embedded AceConfig migration
The addon SHALL package LibStub, CallbackHandler, AceConfigRegistry and LibThatThat with provenance for both clients. It SHALL use NewSettingsRegistry and one native LTT window over the existing values. The package SHALL omit AceGUI and AceConfigDialog.

#### Scenario: Standalone release
- **WHEN** a packaged release runs without sibling addons or externally installed Ace3
- **THEN** settings open and work through the bundled libraries on both supported clients

#### Scenario: Existing saved data
- **WHEN** a player upgrades from the native settings version and relogs
- **THEN** thresholds, buying choices, colors, alpha, row modes, position, character isolation and account-wide learned places are retained

#### Scenario: Missing settings library
- **WHEN** required libraries cannot load or settings registration fails
- **THEN** existing gameplay, events and slash commands still work and opening settings explains the failure without raising a Lua error

#### Scenario: Unified settings entry points
- **WHEN** /cvn settings, /cvn config, /cvn options or the HUD cog is used repeatedly
- **THEN** one LTT settings window opens on Home with no duplicate game categories or callbacks, and optional game-options entries show the same effective values

#### Scenario: Color picker and dependent controls
- **WHEN** a background color change is cancelled or a feature disables its dependent controls
- **THEN** the original color is restored and disabled controls retain values and explain prerequisites using supported Ace controls

### Requirement: Consistent and spacious settings layout
Settings SHALL start at 600×460 like KeepThat and remain resizable. Pages SHALL use compact standard controls, readable headings and section gaps. Dropdowns SHALL fit their labels and choices. Appearance SHALL have Notifications, Status window and Sound subpages. About SHALL show a large name, a muted version and one purpose sentence, with no command list.

#### Scenario: Scan and resize
- **WHEN** any settings page is opened or resized
- **THEN** related controls remain grouped, complete labels are readable, and scrolling keeps every action reachable

#### Scenario: About consistency
- **WHEN** About opens
- **THEN** it shows the name, the version and the purpose sentence, and no commands; `/cvn help` and the README list the commands

### Requirement: Context before settings decisions
Every page and Appearance subpage SHALL explain its purpose before its controls in player language. Visible section guidance SHALL precede choices with material consequences, including automatic purchases, warning thresholds versus buying targets, shared sound behavior, safe previews and diagnostic clearing. Labels SHALL state the decision; tooltips MAY provide further detail.

#### Scenario: Understand without hovering
- **WHEN** a player opens any page without prior documentation
- **THEN** its purpose and related decisions are explained visibly, including confirmation consequences before enabling automatic buying

### Requirement: Consistent debug report window
The debug report SHALL use the native LTT copy window with selected read-only text. Failure SHALL leave the report available for a fresh request and give one chat explanation.

#### Scenario: Copy and reopen
- **WHEN** the report is opened, edited accidentally, closed and opened again
- **THEN** its text remains unchanged and copyable, and reopening shows current diagnostics without leaving duplicate windows

### Requirement: Shared window buttons
The settings window, the debug report and the vendor list SHALL have the shared close button of LibThatThat, 24 by 24 and 4 from the top right corner. No button SHALL show a typed symbol. With a provider that has no shared buttons, the windows SHALL keep its older close button.

#### Scenario: Close
- **WHEN** the player presses the close button of one of these windows
- **THEN** that window closes

### Requirement: AddOns list icon
Both TOC files SHALL name the same Closest Vendor icon with `## IconTexture:`, and the named file SHALL ship inside the addon folder as a square, power-of-two TGA with an alpha channel.

#### Scenario: Icon in the AddOns list
- **WHEN** the player opens the game's AddOns list on Classic Era or WoW Forever
- **THEN** Closest Vendor shows its badge icon next to its name

### Requirement: AddOns list pages
Where supported, Game Settings SHALL list the parent and Restock, Navigation, Appearance, Advanced, Profiles and About. Each launcher SHALL open its own page in one window. Slash commands SHALL remain available without the category APIs.

#### Scenario: Pages under the entry
- **WHEN** the player opens Options > AddOns
- **THEN** Closest Vendor shows its pages under its name, and activating its launcher shows Home

#### Scenario: Same values in both places
- **WHEN** the player changes a setting on a page in the AddOns list and then opens `/cvn settings`
- **THEN** the standalone window shows the same value

### Requirement: Find supplies on Home
Home SHALL end with a Find supplies section holding one standard text input labeled with its purpose. Submitting it SHALL run the same lookup as `/cvn find`. It SHALL store no setting and the other Home controls SHALL stay as they are.

#### Scenario: Submit from Home
- **WHEN** the player types an item name in Find supplies and confirms
- **THEN** the lookup runs and no saved setting changes

#### Scenario: Feature choices stay first
- **WHEN** Home is opened
- **THEN** the warning toggles and ranges come before the Find supplies section

### Requirement: Character settings window
Closest Vendor SHALL open the chosen page in a single shared settings window. Every page SHALL use an LTT renderer. Restock SHALL offer direct links to Ammo, Reagents and Supplies. The sidebar SHALL indent Notifications, Status window and Sound under Appearance, and Ammo, Reagents and Supplies under Restock.

#### Scenario: Character settings window on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the page opens without changing character settings.

### Requirement: KeepThat profile management
The addon SHALL offer Switch profile, Reset Profile, New, Existing Profiles, Copy From and Delete a Profile using the unmodified LTT NewProfilesPage descriptor on every route. LTT alone SHALL confirm changes. The host SHALL apply one authorized write and reject stale, locked or cancelled requests. Profile edits SHALL preserve the account’s learned places, personal waypoints and diagnostic history.

#### Scenario: Upgrade and first use
- **WHEN** a character with existing settings upgrades
- **THEN** its settings and positions remain in its character profile after reload
- **AND** fresh characters start on shared Default

#### Scenario: Switch scope
- **WHEN** the player confirms Switch profile
- **THEN** the character profile switches to Default or any other profile switches to the character profile without copying settings
- **AND** cancellation preserves the original selection and values

#### Scenario: Named profiles
- **WHEN** a player creates a unique name or confirms an existing selection
- **THEN** a new profile starts from addon defaults or the existing profile keeps its saved values
- **AND** invalid, duplicate and reserved names cannot overwrite another profile

#### Scenario: Copy, reset or delete
- **WHEN** a player chooses a destructive action
- **THEN** the confirmation identifies the affected profile and checks it again before applying
- **AND** copying never links the source and destination, reset affects only the active profile and deletion excludes Default, character and in-use profiles

#### Scenario: Test isolation
- **WHEN** temporary test settings are active or profile management is unavailable
- **THEN** the page explains the restriction and no profile mutation is accepted

### Requirement: Regional profile identity
Closest Vendor SHALL preserve existing name and realm keys. For regional names without a realm it SHALL identify the character by first name, surname and ruleset. The header SHALL identify the active profile with a localized Profile label and literal name.

#### Scenario: Regional name on login
- **WHEN** the player has no realm name and both parts of a regional identity are available
- **THEN** Profiles opens between Advanced and About and two characters with different surnames or rulesets keep separate assignments

#### Scenario: Unavailable identity or storage
- **WHEN** the character identity or saved profile data cannot be resolved safely
- **THEN** the shared Profiles page explains which condition prevents changes and offers a next step without modifying a saved profile

### Requirement: Independent reminder examples and reagent controls
Closest Vendor SHALL keep notification audio choices on Sound only. The visual sample SHALL use the selected example and style without audio. A reagent selection SHALL be editable whenever warning or buying rules use it.

#### Scenario: Show a visual example
- **WHEN** a player chooses Silent and opens Notifications
- **THEN** Show sample uses the selected Toast or Warning, with the shared notice settings visible only for Toast
- **AND** closing the page or choosing another sample keeps the chosen cue and channel

#### Scenario: Buy without reagent warnings
- **WHEN** warnings are off and reagent buying is on
- **THEN** the player can exclude a reagent from purchases without enabling warnings or changing purchase approval
- **AND** the warning threshold stays disabled and the purchase target stays enabled
