## MODIFIED Requirements

### Requirement: Plans run under test settings
Each plan SHALL run under the test settings its CheckThat run turns on. Its setup cards SHALL turn the debug log on and reload once, without a test settings command, and SHALL assert that test settings were on at login and that the addon had already seen this run. Its last step SHALL turn test settings off and assert that the tester's own settings were restored. The core plan SHALL require ClosestVendor 1.14.3 and CheckThat 1.0.0 or newer.

#### Scenario: Tester with own settings
- **WHEN** a tester whose settings say "Navigate without asking" runs the core plan
- **THEN** the sell question appears in check 1.1 or check 1.2, and after the last step the tester's settings are as before

#### Scenario: Run callback not working
- **WHEN** the run did not turn test settings on
- **THEN** the setup step fails

#### Scenario: CheckThat too old for the plan
- **WHEN** a tester imports the core plan into a CheckThat older than 1.0.0
- **THEN** CheckThat refuses the plan

#### Scenario: Run commands fit the step card
- **WHEN** a step supplies commands
- **THEN** it SHALL use at most four lines and 255 bytes, including line breaks
