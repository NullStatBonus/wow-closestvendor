# Proposal

## Why

CheckThat's integration contract doc 6 adds the rule "Test settings never outlive a run" (NullStatBonus/wow-checkthat#365). ClosestVendor meets it, except in one case: with a CheckThat that has no run callback (older than 1.0.0), test settings that a run left on stay on at login. The tests also compared one setting, not the whole put-aside copy, and covered only the `ended` run end (#101).

## What Changes

- At login with a CheckThat that has no run callback, test settings that a run turned on are turned off and the player's own settings come back. Test settings typed by hand stay on.
- `tests/ct/test_testsettings.lua` compares the whole put-aside copy (`cfg`, `hud`, `toast`) for each run end (`ended`, `replaced`, `deleted`), with a change and a reload during the run, and for each login case (no run open, CheckThat missing, CheckThat without the callback).
- `AGENTS.md` gets the doc 6 stamp once the Verify commands pass.

## Capabilities

### New Capabilities

### Modified Capabilities
- `checkthat-integration`: test settings left on by a run are also restored at login when CheckThat has no run callback; a run end gives back exactly the copy put aside at its start.

## Impact

- `ClosestVendor/CheckThat.lua`: the login check also runs when CheckThat has no `OnRun`.
- `tests/ct/test_testsettings.lua`, `docs/contracts.md`, `AGENTS.md`, `CHANGELOG.md`. Version 1.14.2.
- Closes #101. Covers part 1 of #99.
