## MODIFIED Requirements

### Requirement: Configurable thresholds
The addon SHALL persist a bag-slot threshold, a durability-percent threshold, an ammo-count threshold and a profession-points threshold in the active profile, settable via slash command, and SHALL allow disabling each trigger independently.

#### Scenario: Custom bag threshold
- **WHEN** the user sets the bag threshold to 5
- **THEN** navigation is requested when free slots are 5 or fewer

#### Scenario: Settings report
- **WHEN** the player runs `/cvn`
- **THEN** the report includes the profession threshold and whether it is on
