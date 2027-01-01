## ADDED Requirements

### Requirement: No auction house for Self-Found characters
The addon SHALL NOT offer or pin an auctioneer while the game says that the character is Self-Found, whatever the setting. When the game cannot say, the setting SHALL decide.

#### Scenario: Self-Found character
- **WHEN** the setting is on, the character is Self-Found and an auctioneer is closer than any vendor
- **THEN** a row click pins the vendor and the list of other sellers has no auctioneer

#### Scenario: List opened before
- **WHEN** a seller list with an auctioneer is open and the character is Self-Found when the player picks it
- **THEN** nothing is pinned

#### Scenario: State unknown
- **WHEN** the game has no answer
- **THEN** the auction house setting decides as before
