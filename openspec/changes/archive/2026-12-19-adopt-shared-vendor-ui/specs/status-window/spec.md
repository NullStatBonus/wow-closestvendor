## ADDED Requirements

### Requirement: Compare destinations
The status window SHALL expand to fit all rows without a scrollbar. The LTT status list SHALL use the outline style for its right-aligned arrows. Closest Vendor SHALL separate alternative selection from waypoint placement. The status window and vendor list SHALL leave keyboard input available to chat and text fields unless the player deliberately focuses a row.

#### Scenario: Compare destinations on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the current waypoint remains unchanged until confirmation.

## MODIFIED Requirements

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

### Requirement: Demo row click
Preview rows SHALL be inert in the shared tracker.

#### Scenario: Demo row click
- **WHEN** the player clicks a preview row
- **THEN** navigation and merchant state stay unchanged
