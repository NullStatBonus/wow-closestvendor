## MODIFIED Requirements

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

### Requirement: Consistent debug report window
The debug report SHALL use the native LTT copy window with selected read-only text. Failure SHALL leave the report available for a fresh request and give one chat explanation.

#### Scenario: Copy and reopen
- **WHEN** the report is opened, edited accidentally, closed and opened again
- **THEN** its text remains unchanged and copyable, and reopening shows current diagnostics without leaving duplicate windows

### Requirement: AddOns list pages
Where supported, Game Settings SHALL list the parent and Restock, Navigation, Appearance, Advanced, Profiles and About. Each launcher SHALL open its own page in one window. Slash commands SHALL remain available without the category APIs.

#### Scenario: Pages under the entry
- **WHEN** the player opens Options > AddOns
- **THEN** Closest Vendor shows its pages under its name, and activating its launcher shows Home

#### Scenario: Same values in both places
- **WHEN** the player changes a setting on a page in the AddOns list and then opens `/cvn settings`
- **THEN** the standalone window shows the same value
