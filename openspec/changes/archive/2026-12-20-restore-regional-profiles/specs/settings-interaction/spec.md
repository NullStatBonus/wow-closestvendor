## ADDED Requirements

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
- **THEN** Show sample uses the selected Toast or Warning, with toast appearance and positioning visible only for Toast
- **AND** closing the page or choosing another sample keeps the chosen cue and channel

#### Scenario: Buy without reagent warnings
- **WHEN** warnings are off and reagent buying is on
- **THEN** the player can exclude a reagent from purchases without enabling warnings or changing purchase approval
- **AND** the warning threshold stays disabled and the purchase target stays enabled
