## MODIFIED Requirements

### Requirement: Plans run under test settings
Each plan SHALL run under the test settings its CheckThat run turns on. Its setup cards SHALL turn the debug log on and reload once, without a test settings command, and SHALL assert that test settings were on at login and that the addon had already seen this run. Its last step SHALL turn test settings off and assert that the tester's own settings were restored. The core plan SHALL require ClosestVendor 1.15.0 and CheckThat 1.0.0 or newer.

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

### Requirement: Core plan proves the foundation
The core plan SHALL prove, in the real game, that: a real bag threshold crossing asks the sell question, and the waypoint shows on Forever and as a chat line on Era; the status window shows the low Bag space row; opening the vendor clears the waypoint and learns it; restoring the threshold removes the Bag space row; the trainer question names a learned profession trainer; and a learned vendor survives `/reload`.

#### Scenario: Automatic advancement
- **WHEN** a core card has sufficient evidence
- **THEN** it advances automatically except for one visual check of the Low label and client route
- **AND** repair and food questions are tested offline

#### Scenario: Real reads
- **WHEN** the sell warning starts in the core plan
- **THEN** its `trigger go sell` line carries the real `bags=` count and a `durability=` value

#### Scenario: Learned vendor survives reload
- **WHEN** the tester reloads after the vendor was learned and opens that vendor again
- **THEN** its learned line says updated or unchanged, not new
