## ADDED Requirements

### Requirement: Settings diagnostics and command reference
Closest Vendor SHALL present Recording, Debug report and Clear with separate instructions. About SHALL show version, purpose, a getting started tip and library status in one column. CLI SHALL list chat commands separately.

#### Scenario: Inspect loaded versions
- **WHEN** a player opens About with the bundled provider
- **THEN** each library shows embedded and active versions and status without a separate expansion action
- **AND** choosing CLI and returning to About retains the active profile
