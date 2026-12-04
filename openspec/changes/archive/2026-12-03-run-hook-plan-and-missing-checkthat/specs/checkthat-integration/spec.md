# Spec Delta

## MODIFIED Requirements

### Requirement: Works without CheckThat
The addon SHALL behave the same whether CheckThat is missing, too old to offer entries, or installed and working. It SHALL NOT change settings or learned data because of CheckThat, except test settings, which follow the CheckThat run. It MAY add debug log lines at login and on a failure.

#### Scenario: CheckThat missing
- **WHEN** the player logs in without CheckThat
- **THEN** the addon starts as usual and the report says `CheckThat: not detected`

#### Scenario: Old CheckThat
- **WHEN** CheckThat is loaded but offers no way to register entries
- **THEN** the addon starts as usual, registers nothing, and the report says `CheckThat: too old`

### Requirement: Plans run under test settings
Each plan SHALL run under the test settings its CheckThat run turns on. Its setup step SHALL turn the debug log on and reload, without a test settings command, and SHALL assert that test settings were on at login and that the addon had already seen this run. Its last step SHALL turn test settings off and assert that the tester's own settings were restored. The core plan SHALL require ClosestVendor 1.14.1 and CheckThat 1.0.0 or newer.

#### Scenario: Tester with own settings
- **WHEN** a tester whose settings say "Navigate without asking" runs the core plan
- **THEN** the sell question appears in check 1.1 or check 1.2, and after the last step the tester's settings are as before

#### Scenario: Run callback not working
- **WHEN** the run did not turn test settings on
- **THEN** the setup step fails

#### Scenario: CheckThat too old for the plan
- **WHEN** a tester imports the core plan into a CheckThat older than 1.0.0
- **THEN** CheckThat refuses the plan

### Requirement: Test settings follow the CheckThat run
When CheckThat offers a run callback, the addon SHALL register it at login. A run start of a ClosestVendor plan SHALL turn test settings on, once per run, and a run end SHALL restore the tester's settings. At login, test settings that a run turned on SHALL be turned off when CheckThat is missing or reports no open ClosestVendor run. Test settings turned on by command SHALL stay on. With a CheckThat that has no callback, nothing SHALL change.

#### Scenario: Run ended early
- **WHEN** test settings were turned on by a run and the tester ends that run before the last step
- **THEN** test settings are off and the tester's own settings are back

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
- **WHEN** the player typed `/cvn testsettings on` and no run is open at login, or CheckThat is missing
- **THEN** test settings stay on

#### Scenario: Old CheckThat
- **WHEN** CheckThat has no run callback
- **THEN** test settings change only by command

#### Scenario: CheckThat removed during a run
- **WHEN** a run turned test settings on and the player logs in without CheckThat
- **THEN** test settings are off and the player's own settings are back
