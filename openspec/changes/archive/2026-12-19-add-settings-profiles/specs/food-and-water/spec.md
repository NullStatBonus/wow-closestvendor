## MODIFIED Requirements

### Requirement: Food and water settings
Food and water SHALL each have an on/off setting, on by default, and their own count threshold from 1 to 40, default 5, saved in the active profile. The settings page SHALL show food and water controls; a class without water SHALL NOT be shown the water controls.

#### Scenario: Separate thresholds
- **WHEN** the player sets the food threshold to 10 and the water threshold to 3
- **THEN** food asks at 10 or fewer and water at 3 or fewer

#### Scenario: Water off
- **WHEN** the player switches water off
- **THEN** no water question is asked and food still asks

#### Scenario: Existing settings
- **WHEN** a player upgrades from a version without these settings
- **THEN** food and water are on, and no other setting changes

### Requirement: Supplies switch
The main settings page SHALL show a "Supplies" checkbox in its Warnings section, and `/cvn supplies on|off` SHALL set it. It SHALL be on by default, saved in the active profile, and SHALL turn food, water, pet food and the healthstone reminder off together when it is off, without changing their own switches. `/cvn` SHALL show its state.

#### Scenario: Supplies off
- **WHEN** the player switches Supplies off while food is on and low
- **THEN** no food question, reminder or red supply row appears, and the food switch is still on

#### Scenario: Back on
- **WHEN** the player switches Supplies on again
- **THEN** each item uses its own switch and threshold as before
