## MODIFIED Requirements

### Requirement: Afford and report
The addon SHALL limit the purchase to what the player can afford and to the quantities the merchant allows, and SHALL print one chat line stating the quantity requested and its quoted cost, or why nothing was bought. Unreadable game data SHALL be treated as unknown and cause no purchase, never a guessed amount.

#### Scenario: Short of gold
- **WHEN** the full top-up costs more than the player holds
- **THEN** only the affordable amount is requested and the chat line says it was partial

#### Scenario: Unreadable data
- **WHEN** the quiver size or merchant price cannot be read
- **THEN** nothing is bought

#### Scenario: Offer changes before confirmation
- **WHEN** the item, price, batch or gold-only status changes before Yes
- **THEN** the addon SHALL discard the order

#### Scenario: Incomplete merchant data
- **WHEN** a price or batch is invalid or the extended cost flag is unknown
- **THEN** the addon SHALL skip that offer without asking or spending

### Requirement: Required level not loaded yet
In "best usable" mode, an offered ammo item whose required level the game has not loaded SHALL count as item data not loaded yet. Even when a lower grade or equipped fallback is cached, the addon SHALL buy nothing, say nothing in chat, and try again when that item's data arrives, as for any item data not loaded yet.

#### Scenario: Level arrives after the merchant opens
- **WHEN** the mode is "best usable", the only arrows offered have a required level not loaded yet, and the data arrives a moment later
- **THEN** the purchase is made (or asked) once, with no "does not sell" line before it

#### Scenario: Two matching grades
- **WHEN** a higher grade loads after a usable lower grade
- **THEN** the addon SHALL wait and select the highest usable grade once
