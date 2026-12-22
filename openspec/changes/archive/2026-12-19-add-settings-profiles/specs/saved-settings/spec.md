## MODIFIED Requirements

### Requirement: Settings are saved per character
The addon SHALL save the profile selection, known professions, hearthstone point, standing and debug log separately for each character. Settings and status and notification positions SHALL belong to the active profile.

#### Scenario: Two characters
- **WHEN** one character sets the bag threshold to 30 and another character logs in
- **THEN** the other character sees that edit only if both use the same profile

### Requirement: A new character starts from the earlier settings
The first new character SHALL seed shared Default from legacy account settings when present or addon defaults otherwise. Further new characters SHALL use the saved Default. Existing characters SHALL migrate their own settings and positions to personal profiles without sharing mutable tables.

#### Scenario: First login after the update
- **WHEN** a new character logs in with no shared Default and legacy account settings have a bag threshold of 7
- **THEN** Default starts with 7 and later edits leave the legacy seed unchanged

#### Scenario: Test mode during upgrade
- **WHEN** temporary settings are active at upgrade
- **THEN** the saved personal settings migrate and temporary edits stay outside all profiles
