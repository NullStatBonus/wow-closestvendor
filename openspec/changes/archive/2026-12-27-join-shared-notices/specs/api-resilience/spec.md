## ADDED Requirements

### Requirement: Hidden unit values
In dungeons the game can hide who a unit is. A value that the game marks as secret SHALL count as unknown before any comparison or text match. The addon SHALL then learn nothing from that unit, and a faction that is hidden SHALL NOT be taken for neutral.

#### Scenario: Hidden nameplate, target or mouseover
- **WHEN** a nameplate appears, or the target or mouseover changes, and the unit's id or name is secret
- **THEN** no error is raised and nothing is learned

#### Scenario: Readable unit afterwards
- **WHEN** a readable vendor that refuses the character is seen next
- **THEN** its standing is remembered as before
