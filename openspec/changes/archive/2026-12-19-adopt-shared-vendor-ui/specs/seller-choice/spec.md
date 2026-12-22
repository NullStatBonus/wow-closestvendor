## ADDED Requirements

### Requirement: Optional seller roles
Closest Vendor SHALL look up NPC roles only through optional NorgannonDB when displaying vendors.

#### Scenario: Optional seller roles on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the label includes a known localized or base role and leaves unavailable roles absent.

## MODIFIED Requirements

### Requirement: Chevron click opens the list
Only the right-aligned chevron SHALL open the list of alternatives. Clicking the row SHALL route directly. Drag and movement mode SHALL suppress activation.

#### Scenario: Chevron click opens the list
- **WHEN** the player opens the chevron
- **THEN** the current destination stays in place

### Requirement: Picking an entry
The shared picker SHALL wait for Set waypoint and recheck eligibility before routing. Cancel SHALL leave navigation unchanged.

#### Scenario: Picking an entry
- **WHEN** the player confirms a selected seller
- **THEN** the addon routes to that seller and reports the result

### Requirement: Menu control
The seller list SHALL use a shared tracker in a window with fixed actions. A native menu MAY serve as a fallback if the shared provider fails.

#### Scenario: Menu control
- **WHEN** the player filters out a selected vendor
- **THEN** the confirmation action becomes disabled
