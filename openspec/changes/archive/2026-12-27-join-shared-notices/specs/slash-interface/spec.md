## MODIFIED Requirements

### Requirement: Initial public settings
The initial public registry SHALL provide the keys, types, bounds, defaults and scopes in the Public key registry scenario. Existing saved values SHALL override new-install defaults. Existing numeric limits SHALL come from the shared command limits rather than copied constants. Additional keys SHALL be documented with validation and scenarios.

#### Scenario: Read and write the primary key
- **WHEN** `/cvn set bags.threshold 2` is followed by get for that key
- **THEN** get returns the same effective value and existing UI reflects it

#### Scenario: Public key registry
- **WHEN** a supported public key is read or written
- **THEN** the following registry applies; old stored alpha is migrated without changing effective brightness:

| Key | Type / bounds | New-install default | Scope |
| --- | --- | --- | --- |
| bags.threshold | integer, current Commands.LIMITS.bag bounds | 2 | character |
| appearance.notification-style | enum warning/toast | toast | character |
| appearance.hud.background-opacity | integer 0–100 | 100 | character |
| appearance.hud.text-opacity (text and icons together) | integer 0–100 | 100 | character |
| appearance.hud.icon-opacity | integer 0–100 | 100 | character |
| appearance.hud.scale | integer 50–200 | 100 | character |
| appearance.hud.locked | boolean on/off | off | character |
| appearance.toast.background-opacity | integer 0–100 | 100 | character |
| appearance.toast.text-opacity | integer 0–100 | 100 | character |
| appearance.toast.scale | integer 50–200 | 100 | character |
