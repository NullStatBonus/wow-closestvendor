# checkthat-integration Specification

## Purpose

Let the CheckThat test runner read what ClosestVendor decides, without making CheckThat a dependency.

## Requirements

### Requirement: Works without CheckThat
The addon SHALL behave the same whether CheckThat is missing, too old to offer entries, or installed and working. It SHALL NOT change settings or learned data because of CheckThat, except test settings, which follow the CheckThat run. It MAY add debug log lines at login and on a failure.

#### Scenario: CheckThat missing
- **WHEN** the player logs in without CheckThat
- **THEN** the addon starts as usual and the report says `CheckThat: not detected`

#### Scenario: Old CheckThat
- **WHEN** CheckThat is loaded but offers no way to register entries
- **THEN** the addon starts as usual, registers nothing, and the report says `CheckThat: too old`

### Requirement: Entries at login
When CheckThat is loaded at login, the addon SHALL register its entries once: `version` (major*10000 + minor*100 + patch, nothing when unknown), `setting` (the value `/cvn get <key>` prints, nothing for an unknown key) and `integration` (the CheckThat status). Entries SHALL have no side effects (not even a debug log line), return scalars of at most 100 characters, and never return character names.

#### Scenario: Version
- **WHEN** CheckThat calls `version` on ClosestVendor 1.11.0
- **THEN** it returns 11100

#### Scenario: Setting
- **WHEN** CheckThat calls `setting` with `bags.threshold` at its default
- **THEN** it returns `2`

#### Scenario: Entry error
- **WHEN** an entry raises an error
- **THEN** it returns `error: <message>` and the integration stays on

### Requirement: Active warning entry
The addon SHALL register an `active` entry that returns the warning request open or active now (`sell`, `repair`, `ammo`, `food`, `water`, `pet`, or `reagent <item id>`), and nothing when there is none. It SHALL follow the same rules as the other entries.

#### Scenario: Sell question open
- **WHEN** the sell question is open and CheckThat calls `active`
- **THEN** it returns `sell`

#### Scenario: No request
- **WHEN** no warning request is open or active
- **THEN** `active` returns no value

### Requirement: Vendor and navigation entries
The addon SHALL register the entries `learned(kind[, npcId])` (a count of learned vendors, trainers or auctioneers, or `true` when that npc is learned; nothing for an unknown kind or npc), `standing(npcId)` (`true`, `false` or nothing), `nav()` (the waypoint method in use now: `tomtom`, `waypointui`, `native` or `chat`, from a value kept current without reading the game in the entry) and `external()` (the NorgannonDB state the report shows). They SHALL follow the same rules as the other entries.

#### Scenario: Learned count
- **WHEN** CheckThat calls `learned` with `vendors` before any vendor is learned
- **THEN** it returns 0

#### Scenario: Waypoint method after a settings change
- **WHEN** the player picks the game waypoint on the settings page and CheckThat calls `nav`
- **THEN** it returns `native`

### Requirement: Window, config and reagent entries
The addon SHALL register `window([group])` (`hidden`, `demo`, `shown: <rows>`, only that group's rows when a group is given, or nothing when unknown), `config(name)` (an allowlisted saved setting or `hudRow.<group>`, nothing for other names) and `reagents([id])` (the watched reagents and counts from the last check, nothing when the class or a count is unknown). Each SHALL read values the addon keeps and never the game, and follow the same rules as the other entries.

#### Scenario: Window hidden
- **WHEN** the status window is hidden and CheckThat calls `window`
- **THEN** it returns `hidden`

#### Scenario: Name not allowed
- **WHEN** CheckThat calls `config` with a name that is not on the list
- **THEN** it returns no value

#### Scenario: Reagent count unread
- **WHEN** the last check could not read the count of a watched reagent and CheckThat calls `reagents`
- **THEN** it returns no value, never `none`

### Requirement: Failure turns the integration off
If a CheckThat call raises an error, the addon SHALL stop calling CheckThat for the rest of the session and keep the reason, so the report shows `CheckThat: failed: <why>` even with the debug log off.

#### Scenario: Registration raises
- **WHEN** CheckThat raises while an entry is registered
- **THEN** no further CheckThat calls are made and the report shows the failure

### Requirement: Plan of record
The repository SHALL hold one core plan, `plans/closestvendor.yaml`, as the release gate. A feature plan, `plans/closestvendor.<feature>.yaml`, MAY be added when a feature is built or changed; it is not part of the release gate. Each plan SHALL stay under 25 steps with its own section range, start with a version check and end with a Lua error check. Step ids `cv.s<N>.<M>` SHALL be unique, in order, and never renumbered or reused, and every "test plan" reference SHALL name a step a plan has.

#### Scenario: Reference check
- **WHEN** a doc cites a numbered plan check (as "test plan" and a step number) that no plan step has
- **THEN** the automated tests fail

#### Scenario: Plan too long
- **WHEN** a plan has 25 steps or more
- **THEN** the automated tests fail

#### Scenario: Plan set
- **WHEN** the core plan is missing, a plan file is not in the plan list, or a plan does not start with its version step
- **THEN** the automated tests fail

#### Scenario: Retired id reused
- **WHEN** a plan has a step id that an earlier version of the plans removed, or a section from s10 to s29 (the removed ui and addons plans)
- **THEN** the automated tests fail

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

### Requirement: Core plan needs one ordinary character
The core plan SHALL be runnable by one character of any class and any level with no profession, standing in a capital city near a vendor, a repair vendor and a profession trainer, with at least 3 free bag slots and no addon besides ClosestVendor and CheckThat. No core plan step SHALL need a class, a profession, an instance, combat or another addon. A step for one client SHALL be limited to that client.

#### Scenario: Class-gated step
- **WHEN** a core plan step's setup names a class, a profession, a dungeon, a fight or another addon
- **THEN** the automated tests fail

#### Scenario: Either client
- **WHEN** the core plan runs on WoW Forever or on Classic Era
- **THEN** each step is either shown for that client or limited to the other client, and no step is blocked for this character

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

### Requirement: Core plan reads like player steps
Each core plan step's action text SHALL be one player-language sentence, without slash commands or color codes; the commands SHALL appear only behind Run. Each Expect SHALL describe what the player sees, not what is logged. No step SHALL exist only to restore a setting.

#### Scenario: Command in action text
- **WHEN** a core plan step's action text contains `/cvn` or a `|cff` color code
- **THEN** the automated tests fail

### Requirement: Deterministic release checks
The release suite SHALL exercise both clients with explicit inventory for bag warnings and disable automatic ammo orders during core merchant checks.

#### Scenario: Food and bag space
- **WHEN** a stocked character has full bags
- **THEN** only the bag warning appears

#### Scenario: Low food with free space
- **WHEN** an empty backpack has ample room
- **THEN** the food warning appears

#### Scenario: Other resources are low at login
- **WHEN** the core plan reloads with low ammo and water
- **THEN** setup SHALL suppress unrelated warnings before the sell check and leave the player's settings intact

#### Scenario: Classic Era routing
- **WHEN** the character runs only Closest Vendor and CheckThat on Era
- **THEN** the plan SHALL use automatic navigation and require chat coordinates
