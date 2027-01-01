## ADDED Requirements

### Requirement: Supplies in the reagent bag
On a client with a reagent bag, the addon SHALL count the food, drink and pet food in it as carried. It SHALL NOT count that bag as free space or as room for a purchase. When a slot of the bag cannot be read, the counts SHALL be unknown, never low.

#### Scenario: Raw meat in the reagent bag
- **WHEN** a hunter's pet eats meat and 20 Chunks of Boar Meat are in the reagent bag
- **THEN** pet food is not low
