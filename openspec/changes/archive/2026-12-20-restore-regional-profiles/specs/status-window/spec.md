## ADDED Requirements

### Requirement: Status window heading
The live heading SHALL show only Closest Vendor. A separate Preview label SHALL appear only when previewing. The settings cog SHALL follow text and icon opacity without a fill or border of its own.

#### Scenario: Scale a visible status window
- **WHEN** a player changes the window scale between 50, 100 and 200 percent with a visible background
- **THEN** the cog stays clear of the heading, shows a Settings tooltip and opens settings
- **AND** the live row width stays constant in local units
