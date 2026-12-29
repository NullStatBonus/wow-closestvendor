# api-resilience Specification

## Purpose
Keep the addon working, without errors, when a game function is missing or behaves differently on a client.

## Requirements

### Requirement: Guarded game calls
The addon SHALL read game state only through a single adapter that guards each call, so that a missing or throwing function yields "no data" instead of an error.

#### Scenario: Function missing
- **WHEN** a game function the addon uses does not exist on the client
- **THEN** no error is raised and the trigger that needs it does not fire

#### Scenario: Function throws
- **WHEN** a game function raises an error
- **THEN** the error does not reach the player and the other triggers keep working

#### Scenario: Slot data missing
- **WHEN** the durability of one equipment slot cannot be read
- **THEN** that slot is ignored and the others are still checked

### Requirement: Unknown is not zero
When no bag reports its free slots, the addon SHALL treat the count as unknown and SHALL NOT request navigation for full bags.

#### Scenario: Bag API unavailable
- **WHEN** every bag query fails
- **THEN** no sell request is made

#### Scenario: Some bags unreadable
- **WHEN** some bags report free slots and others fail
- **THEN** only the readable bags are counted

### Requirement: Failed timer is not scheduled
When the game's timer call fails, the addon SHALL treat the timer as not scheduled, so work that waits on it (a status window redraw, a re-check while a map position is missing) can be scheduled again later instead of waiting forever.

#### Scenario: Timer call throws
- **WHEN** the timer function raises an error
- **THEN** the call reports not scheduled, the error is logged once, and a later redraw request tries again

### Requirement: Hidden unit values
In dungeons the game can hide who a unit is. A value that the game marks as secret SHALL count as unknown before any comparison or text match. The addon SHALL then learn nothing from that unit, and a faction that is hidden SHALL NOT be taken for neutral.

#### Scenario: Hidden nameplate, target or mouseover
- **WHEN** a nameplate appears, or the target or mouseover changes, and the unit's id or name is secret
- **THEN** no error is raised and nothing is learned

#### Scenario: Readable unit afterwards
- **WHEN** a readable vendor that refuses the character is seen next
- **THEN** its standing is remembered as before
