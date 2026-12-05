# Design

## Names in the contract

The contract's placeholders map to ClosestVendor as follows: `MyAddonCharDB` is `ClosestVendorCharDB`, `cfg` is the three tables `cfg`, `hud` and `toast`, `saved` is `realSettings` (`{ cfg, hud, toast }`), and `testRun` is `testRun`. `EnterTestMode` is `runStarted` and `LeaveTestMode` is `runEnded` and `runGone` in `Core.lua`, which call `Commands.SwapSettings`.

## Decisions

- **D1. A CheckThat without `OnRun` restores like a missing CheckThat.** No run can be open without the callback, so `RegisterRunHook` calls `runGone` before it logs `checkthat: run hook not available`. `runGone` acts only when `testRun` is set, so test settings typed by hand stay on.
- **D2. The leftover tests build their leftovers in game.** The restore runs `normalize` on the restored `cfg`, which fills in defaults. A hand-written `savedVariables` copy would need every default. So each test sets the player's settings, turns test settings on, sets `testRun` and changes a setting, then reloads, and compares the whole tables with the copy taken before.
- **D3. The run end stays out of the plans.** No plan step can see the end of its own run. `tests/ct/test_testsettings.lua` proves `test settings: run ended: <reason>`.
