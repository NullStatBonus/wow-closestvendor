# Spec Delta

## MODIFIED Requirements

### Requirement: Test settings follow the CheckThat run
When CheckThat offers a run callback, the addon SHALL register it at login. A run start of a ClosestVendor plan SHALL turn test settings on, once per run, and every run end (`ended`, `replaced` or `deleted`) SHALL restore the tester's settings. At login, test settings that a run turned on SHALL be turned off when CheckThat is missing, has no run callback, or reports no open ClosestVendor run. Turning them off SHALL give back exactly the copy put aside at the run start (the settings, the status window place and the notification place) and SHALL drop changes made during the run. Test settings turned on by command SHALL stay on.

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
