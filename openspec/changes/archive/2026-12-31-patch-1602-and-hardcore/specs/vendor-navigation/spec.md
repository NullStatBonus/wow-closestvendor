## ADDED Requirements

### Requirement: Waypoint kept when tracking is refused
When the game places the addon's map waypoint but refuses to track it, the addon SHALL keep that waypoint as its own, SHALL NOT use another method as well, and SHALL remove it when navigation ends.

#### Scenario: Tracking refused
- **WHEN** the game waypoint is set and the tracking call fails
- **THEN** the waypoint stays on the map, no chat location is printed and the debug log says that tracking was refused

#### Scenario: Same point on another map
- **WHEN** the player replaced the waypoint with one at the same coordinates on another map
- **THEN** navigation ending leaves it alone
