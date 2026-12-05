# Tasks

## 1. Tests (contract doc 6)

- [x] 1.1 In `tests/ct/test_testsettings.lua`, add a whole-table test for each run end (`ended`, `replaced`, `deleted`) with a change and a reload during the run. Verify they pass, and fail when `SwapSettings` does not restore `hud`.
- [x] 1.2 Switch the login tests (no run open, CheckThat missing) to whole-table compares, and add one with `checkThat = { api = 2 }`. Keep the api 2 test with no leftovers and the hand-toggle test. Verify the api 2 leftover test fails on both clients before the fix.

## 2. Fix

- [x] 2.1 In `ClosestVendor/CheckThat.lua`, call `runGone` when CheckThat has no `OnRun`, and update the comment above `CT.RegisterRunHook`. Verify the test from 1.2 passes, fails with the call removed, and passes again.

## 3. Docs and stamp

- [x] 3.1 In `docs/contracts.md`, say that `test settings: no run open at login` is also written with a CheckThat without `OnRun`, and that `tests/ct/test_testsettings.lua` proves `test settings: run ended: <reason>`.
- [x] 3.2 Run `make test`, `make check` and the Verify commands on each plan. When all pass, raise the stamp in `AGENTS.md` to doc 6.
