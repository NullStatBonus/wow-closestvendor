## MODIFIED Requirements

### Requirement: Deterministic release checks
The release suite SHALL exercise both clients with explicit inventory for bag warnings and disable automatic ammo orders during core merchant checks.

#### Scenario: Food and bag space
- **WHEN** a stocked character has full bags
- **THEN** only the bag warning appears

#### Scenario: Low food with free space
- **WHEN** an empty backpack has ample room
- **THEN** the food warning appears

#### Scenario: Other resources are low at login
- **WHEN** the core plan reloads with low ammo and water
- **THEN** setup SHALL suppress unrelated warnings before the sell check and leave the player's settings intact

#### Scenario: Classic Era routing
- **WHEN** the character runs only Closest Vendor and CheckThat on Era
- **THEN** the plan SHALL use automatic navigation and require chat coordinates
