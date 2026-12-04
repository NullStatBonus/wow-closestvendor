# Proposal

## Why

A CheckThat run turns test settings on and gives the tester's own settings back when it ends (1.14.0). A tester who removes or turns off CheckThat during a run never gets them back: login only checks for a closed run when CheckThat is there (#91, gap 8). CheckThat 1.0.0 also released the run callback, so the core plan can now prove it in the real game (#81).

## What Changes

- At login without CheckThat, test settings that a run turned on are turned off and the player's own settings come back. Test settings typed by hand stay on.
- The core plan relies on the run callback: its setup step no longer runs `/cvn testsettings on`, and it checks that the run turned test settings on.
- The core plan needs CheckThat 1.0.0 or newer and ClosestVendor 1.14.1 or newer.
- `AGENTS.md` gets the CheckThat contract stamp once its checks pass (#91).

## Capabilities

### New Capabilities

### Modified Capabilities
- `checkthat-integration`: test settings left on by a run are also restored when CheckThat is missing; plans get test settings from the run instead of a command.

## Impact

- `ClosestVendor/CheckThat.lua`: the login check also runs without CheckThat.
- `plans/closestvendor.yaml`, `tests/test_plan.lua`, `tests/ct/test_testsettings.lua`.
- `docs/contracts.md`, `docs/test-plan.md`, `AGENTS.md`, `CHANGELOG.md`. Version 1.14.1.
- Closes #81 and #91.
