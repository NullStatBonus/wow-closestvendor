## MODIFIED Requirements

### Requirement: Shared support copy
Closest Vendor SHALL render a read-only support snapshot through the shared copy window when available.

#### Scenario: Shared support copy on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the report includes the effective sound channel and remains selectable.

#### Scenario: A short report is replaced
- **WHEN** the player opens a one-line diagnostic report and requests a fresh one
- **THEN** the selected editor fills the available report area on both opens and contains only the latest text
