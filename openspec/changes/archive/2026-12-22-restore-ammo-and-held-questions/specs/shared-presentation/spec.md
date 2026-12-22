## ADDED Requirements

### Requirement: Warnings wait for an open question
A warning that needs a question while another owner's question is open SHALL wait without being marked as handled, and SHALL be asked after that question closes if its condition still holds. A warning whose question cannot be shown SHALL NOT block other warnings.

#### Scenario: Warning during another question
- **WHEN** bags become full while a purchase question is open
- **THEN** the purchase question stays, and the sell question is asked after it closes if bags are still full

#### Scenario: Interface hidden
- **WHEN** the player hides the interface while a warning's question is open
- **THEN** the question closes without an answer, and is asked again after the interface returns if its condition still holds

### Requirement: Purchase questions take turns
When ammo and reagent buying both ask first at one merchant, the second question SHALL wait and SHALL be asked after the first is accepted or declined. Closing the merchant window SHALL drop a waiting question.

#### Scenario: Ammo declined
- **WHEN** a merchant sells both, both ask first, and the player declines the ammo question
- **THEN** the reagent question is asked with the merchant window still open

### Requirement: Item choice menu
When several items match `/cvn find`, the addon SHALL list them in a menu at the pointer, headed by its title.

#### Scenario: Several matches
- **WHEN** the player searches for text that matches several items
- **THEN** the titled list opens at the pointer, inside the screen

## MODIFIED Requirements

### Requirement: Consistent settings and window actions
ClosestVendor SHALL use the shared Close button for addon windows, explain Settings sections, and present Enable debug recording, Show debug report and Clear recording in order. Ammo controls SHALL require an equipped or carried bow, crossbow or gun. Ammo controls, warnings, status rows and buying SHALL work on every profile. Unavailable controls SHALL retain saved values.

#### Scenario: Review the controls
- **WHEN** a player opens Advanced and inspects Debug
- **THEN** the recording toggle precedes report and clear actions
- **AND** closing Settings leaves the selected profile intact

#### Scenario: Ammo on a personal profile
- **WHEN** a character on a personal profile has a bow equipped and arrows at or below the threshold
- **THEN** the ammo warning is requested
