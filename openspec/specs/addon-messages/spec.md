# addon-messages Specification

## Purpose
What the addon tells other addons through the message bus of LibThatThat. Messages show nothing to the player.

## Requirements

### Requirement: Supplies kept for other addons
The addon SHALL answer the shared `keep-item` question of LibThatThat's messages. It SHALL answer keep, with a short reason, for a reagent, ammunition, food, drink or pet food that is watched for this character now. It SHALL answer not kept when the player turned that watch off, and SHALL give no answer for any other item. An answer SHALL use only the settings and the last check, and SHALL NOT read the game.

#### Scenario: Watched supply
- **WHEN** another addon asks about food while the food warning is on
- **THEN** the answer is to keep it, with the reason "A supply you watch"

#### Scenario: Watch turned off
- **WHEN** the player turned the food warning off
- **THEN** the answer for food is that it is not kept

#### Scenario: Bought although not watched
- **WHEN** a warning is off but the addon buys that ammunition or reagent
- **THEN** the addon gives no answer

#### Scenario: Any other item
- **WHEN** another addon asks about an item that is not a watched supply
- **THEN** the addon gives no answer and reports no failure
