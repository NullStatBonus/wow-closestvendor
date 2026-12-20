## MODIFIED Requirements

### Requirement: Profession threshold setting
The addon SHALL persist a profession threshold for the active profile (default 10 points, 0 to 300) and an on/off switch, settable with `/cvn trade <points>`, `/cvn trade on` and `/cvn trade off`, and SHALL ask nothing while the switch is off.

#### Scenario: Custom threshold
- **WHEN** the player runs `/cvn trade 25` and a profession is 20 points from its cap
- **THEN** the question is asked

#### Scenario: Switched off
- **WHEN** the player runs `/cvn trade off`
- **THEN** no profession question is asked

#### Scenario: Out of range
- **WHEN** the player runs `/cvn trade 301`
- **THEN** the setting is unchanged and the addon says so
