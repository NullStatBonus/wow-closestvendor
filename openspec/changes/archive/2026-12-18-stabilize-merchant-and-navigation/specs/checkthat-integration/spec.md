## ADDED Requirements

### Requirement: Deterministic release checks
The release suite SHALL exercise both clients with explicit inventory for bag warnings and disable automatic ammo orders during core merchant checks.

#### Scenario: Food and bag space
- **WHEN** a stocked character has full bags
- **THEN** only the bag warning appears

#### Scenario: Low food with free space
- **WHEN** an empty backpack has ample room
- **THEN** the food warning appears

## MODIFIED Requirements

### Requirement: Core plan reads like player steps
Each core plan step's action text SHALL be one player-language sentence, without slash commands or color codes; the commands SHALL appear only behind Run. Each Expect SHALL describe what the player sees, not what is logged. No step SHALL exist only to restore a setting.

#### Scenario: Command in action text
- **WHEN** a core plan step's action text contains `/cvn` or a `|cff` color code
- **THEN** the automated tests fail

### Requirement: Test settings follow the CheckThat run
At login, register the CheckThat run callback when available. Each ClosestVendor run SHALL enable test settings once. On end, replacement or deletion, restore the original settings and both window positions, discarding test changes. Also restore them at login if CheckThat, its callback or the open run is missing. Manually enabled test settings SHALL stay on.

#### Scenario: Run ended early
- **WHEN** test settings were turned on by a run and the tester ends that run before the last step
- **THEN** test settings are off and the tester's own settings are back

#### Scenario: Every run end
- **WHEN** a run turned test settings on, a setting changed and the game reloaded during the run, and the run ends because it ended, another run replaced it, or the tester deleted it
- **THEN** the settings, the status window place and the notification place are exactly as before the run

#### Scenario: Reload after the last step
- **WHEN** the last step turned test settings off and the tester reloads while the run is still open
- **THEN** test settings stay off

#### Scenario: Run gone at login
- **WHEN** test settings were turned on by a run, and at the next login CheckThat reports no open ClosestVendor run
- **THEN** test settings are off and the tester's own settings are back

#### Scenario: Another run at login
- **WHEN** a run left test settings on and changed them, it ended while the addon was not loaded, and another run is open at the next login
- **THEN** the new run uses fresh defaults and the tester's own settings stay put aside

#### Scenario: Turned on by hand
- **WHEN** the player typed `/cvn testsettings on` and no run is open at login, CheckThat is missing, or CheckThat has no run callback
- **THEN** test settings stay on

#### Scenario: Old CheckThat
- **WHEN** CheckThat has no run callback
- **THEN** no run turns test settings on, and test settings that a run left on are turned off at login

#### Scenario: CheckThat removed during a run
- **WHEN** a run turned test settings on and the player logs in without CheckThat
- **THEN** test settings are off and the player's own settings are back
