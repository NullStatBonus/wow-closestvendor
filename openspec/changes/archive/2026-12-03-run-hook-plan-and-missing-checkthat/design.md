# Design

## Context

`CT.RegisterRunHook` in `ClosestVendor/CheckThat.lua` returns early when CheckThat is missing, before it calls `runGone`. A scratch ct test with `checkThat = "missing"` and a saved `testRun` reproduced the fault on both clients.

A run starts before the plan's setup step turns the debug log on, so `test settings: run started` is never logged in a normal run. After the setup step's reload, the fake client logs, in this order: `---- login ----`, `test settings: on at login`, `test settings: run already seen`, `checkthat: run hook registered`.

## Goals / Non-Goals

**Goals:** the player's own settings come back when CheckThat is gone; the core plan proves the run callback in the real game.

**Non-Goals:** restoring with a CheckThat that is loaded but has no callback (it cannot say whether a run is open); a feature plan.

## Decisions

- **Call `runGone` when CheckThat is missing.** It acts only when `ClosestVendorCharDB.testRun` is set, so test settings typed by hand stay on. The existing line `test settings: no run open at login` is reused.
- **No new plan step.** The setup step (cv.s0.2) drops `/cvn testsettings on` and asserts the four lines above in that order. With the command gone, `on at login` can only come from the run. Alternative: a separate step, as #81 suggests. Rejected: it would read the same lines again.
- **The run's end has no plan step.** The addon restores after the run has closed, when no step can check it. `tests/ct/test_testsettings.lua` covers it, and the reviewer reads `test settings: run ended: ended` in the collected log.
- **The last step keeps `/cvn testsettings off`.** It proves the restore while the run is still open.
- **`commands: [ /cvn ]` in the plan.** `ct compile` then writes `needs: 2`, so a CheckThat older than 1.0.0 refuses the import instead of failing the setup step.
- **The contract stamp is last.** The contract allows it only after every Verify command passes.

## Risks / Trade-offs

- [The tester typed `/cvn testsettings on` and changed settings before the run] → The run does not reset them, so a step can fail. Typing `/cvn testsettings off` before the run avoids it; the preamble says so.
- [The setup step is repeated after the last step] → Test settings stay off and the setup step fails. Start a new run.
