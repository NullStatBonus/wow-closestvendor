## MODIFIED Requirements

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

### Requirement: AddOns list pages
Where the game supports addon settings categories, the Closest Vendor entry in Options > AddOns SHALL open Home, and Restock, Navigation, Appearance, Advanced, Profiles and About SHALL be listed under it in tree order, each opening that page of the same settings tree. A failure to register these entries SHALL leave the standalone settings window working.

#### Scenario: Pages under the entry
- **WHEN** the player opens Options > AddOns
- **THEN** Closest Vendor shows its pages under its name, and selecting the entry shows Home

#### Scenario: Same values in both places
- **WHEN** the player changes a setting on a page in the AddOns list and then opens `/cvn settings`
- **THEN** the standalone window shows the same value

## ADDED Requirements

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
