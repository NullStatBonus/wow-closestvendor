## Context

Validation accepts long command lists that the card cannot display.

## Decisions

Keep existing step IDs, append setup steps, and reload once after temporary settings are ready. Check commands against the four-line and 255-byte macro limits.

## Risks

A valid command can still be unavailable during combat. Keep the tester out of combat.

## Verification limits

CheckThat issue [#1013](https://github.com/NullStatBonus/wow-checkthat/issues/1013) tracks the gap between strict validation and the in-game macro limit. App.MacroText rejected both previous setup cards and accepted all 15 revised command cards.

The newer doc 10 handoff remains unverified. The original core plan lacks a purpose declaration, exceeds the 12-card foundation review threshold and lacks instrumented scenario maps. Keep the doc 9 stamp until that migration passes.
