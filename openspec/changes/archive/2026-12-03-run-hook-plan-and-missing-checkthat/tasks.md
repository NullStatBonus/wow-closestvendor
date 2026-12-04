# Tasks

## 1. Restore without CheckThat (#91, gap 8)

- [x] 1.1 Add a ct test to `tests/ct/test_testsettings.lua` (`checkThat = "missing"`): a saved `testRun` with test settings on gives the player's own settings back at login, and test settings without a `testRun` stay on. Verify the first case fails on both clients before the fix.
- [x] 1.2 In `ClosestVendor/CheckThat.lua`, call `runGone` when CheckThat is missing, and update the comment above `CT.RegisterRunHook`. Verify with `make test`.
- [x] 1.3 In `docs/contracts.md`, say that `test settings: no run open at login` is also written without CheckThat. Verify the text matches the code.

## 2. Core plan checks the run callback (#81)

- [x] 2.1 In `tests/test_plan.lua`, require the new setup step (no `/cvn testsettings on`; the four log lines in order) and version 11401. Verify it fails on the current plan.
- [x] 2.2 In `plans/closestvendor.yaml`, change cv.s0.2 and its title, set cv.s0.1 to 1.14.1, add `commands: [ /cvn ]`, and tell the tester in the preamble to turn test settings off before the run. Verify with `make test` and `make plan`, and that the compiled plan has `needs: 2`.
- [x] 2.3 In `docs/contracts.md`, move `run already seen` and `run hook registered` from diagnostic to cv.s0.2. Update the setup rule in `AGENTS.md` and the CheckThat version in `docs/test-plan.md`. Verify with `make test`.

## 3. Contract stamp (#91)

- [x] 3.1 Run each Verify command of the CheckThat contract. When all pass, put the stamp line and the two contract bullets first in the `## CheckThat` section of `AGENTS.md`. Verify `ct validate` gives no stamp warning.

## 4. In-game run

- [ ] 4.1 The author runs the core plan on WoW Forever and on Classic Era, ends each run and types `/reload`. Verify with `ct collect` that every step passed and the log has `test settings: run ended: ended`.
- [ ] 4.2 Run `ct drift plans/closestvendor.yaml --dest evidence --expect-version 1.14.1` and add `offline.predicts` for the steps an offline step predicts. Verify with `make plan`.

## Workflow follow-up

- Set version 1.14.1 in both TOC files before the in-game run, because the plan's first step checks it. Write the `## 1.14.1` CHANGELOG section at archive.
- Archive, commit, open the PR with the tests listed, and close #81 and #91.
