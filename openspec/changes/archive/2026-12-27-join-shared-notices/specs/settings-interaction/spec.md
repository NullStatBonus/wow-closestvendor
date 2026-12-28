## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Consistent control vocabulary
Applicable controls SHALL use the names and order of LibThatThat's settings standard: Show sample, Size, Background color, Background opacity, Text opacity, Icon opacity, Lock position, Move, Reset position and Default look, and Record debug information and Show debug report. Dependent controls SHALL retain their values while disabled and explain the enabling prerequisite only while disabled.

#### Scenario: Disabled dependency
- **WHEN** a feature is off and its appearance controls are shown
- **THEN** the saved values remain visible with an explanation and cannot be accidentally overwritten

#### Scenario: Reset scope
- **WHEN** Reset position is used
- **THEN** only position resets and colors, scale, opacity, thresholds and profile data remain unchanged
