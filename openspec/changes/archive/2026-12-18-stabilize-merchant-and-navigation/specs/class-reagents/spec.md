## MODIFIED Requirements

### Requirement: Reagent purchase report and unknown data
The addon SHALL print one chat line naming each reagent requested with its count and the quoted total, saying when money or bag room cut it short, or saying why nothing was bought when that was money or bag room. Single items SHALL be bought in as few calls as the merchant allows. Unreadable bags, money or merchant data SHALL cause no purchase; a reagent whose count, stack size or price cannot be read SHALL be skipped.

#### Scenario: Report
- **WHEN** 5 Arcane Powder and 10 Rune of Teleportation are requested
- **THEN** one chat line names both with their counts and the quoted cost

#### Scenario: Unreadable data
- **WHEN** the bag contents or the money cannot be read
- **THEN** nothing is bought

#### Scenario: Offer changes before confirmation
- **WHEN** the item, price, batch or gold-only status changes before Yes
- **THEN** the addon SHALL discard the order

#### Scenario: Incomplete merchant data
- **WHEN** a price or batch is invalid or the extended cost flag is unknown
- **THEN** the addon SHALL skip that offer without asking or spending
