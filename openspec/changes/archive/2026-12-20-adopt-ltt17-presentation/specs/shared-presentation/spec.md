## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Owned questions
The addon SHALL present one LTT decision at a time. It SHALL identify both alternatives for a map choice. It SHALL reject dismissed, busy, superseded and stale answers. A purchase SHALL require a valid merchant, item, quantity, stock and price when accepted.

#### Scenario: Merchant changed
- **WHEN** a player answers an old question after a merchant or offer changes
- **THEN** no purchase occurs

#### Scenario: Competing requests
- **WHEN** another owner asks while a question is open
- **THEN** neither action runs from the conflict and no answer is replayed
