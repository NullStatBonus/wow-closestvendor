## MODIFIED Requirements

### Requirement: Reagent thresholds
Ammo SHALL keep its own count threshold (default 200). All reagents SHALL share one count threshold, default 5, from 1 to 40, saved in the active profile.

#### Scenario: Separate scales
- **WHEN** the player sets the ammo threshold to 300 and the reagent threshold to 10
- **THEN** ammo asks at 300 or fewer and reagents at 10 or fewer

#### Scenario: Existing settings
- **WHEN** a player who switched ammo off in an earlier version loads the addon
- **THEN** reagent questions start off too, with no other settings lost

### Requirement: Reagents have their own switch
Reagent questions SHALL have an on/off setting of their own, on by default and saved in the active profile, shown as a "Reagents" checkbox in the Warnings section of the main settings page (the reagent threshold and the per-reagent checkboxes are on the Reagents page), and set by `/cvn reagents on|off`. The ammo switch SHALL NOT affect reagents, and the reagents switch SHALL NOT affect ammo. A character saved before this setting existed SHALL start with its ammo switch's value.

#### Scenario: Ammo off, reagents on
- **WHEN** the player switches ammo off and reagents are on and low
- **THEN** the reagent question is still asked and no ammo question is

#### Scenario: Reagents off, ammo on
- **WHEN** the player runs `/cvn reagents off`
- **THEN** no reagent question is asked and ammo questions still are

#### Scenario: Earlier settings
- **WHEN** a character saved with the ammo switch off loads the addon
- **THEN** its reagents switch starts off
