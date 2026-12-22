## MODIFIED Requirements

### Requirement: Pet food settings and commands
Pet food SHALL have an on/off setting, on by default, and its own count threshold from 1 to 40, default 5, saved in the active profile. The addon SHALL provide `/cvn petfood <count>`, `/cvn petfood on|off` and `/cvn test petfood`. A count outside 1 to 40 SHALL print a message and change nothing. The settings page SHALL show the pet food controls only to hunters.

#### Scenario: Switch off
- **WHEN** the player runs `/cvn petfood off`
- **THEN** no pet food question is asked

#### Scenario: Test without a pet
- **WHEN** a hunter with no pet out runs `/cvn test petfood`
- **THEN** chat says there is no pet to feed and no dialog appears

#### Scenario: Non-hunter
- **WHEN** a mage opens the settings page
- **THEN** no pet food controls are shown
