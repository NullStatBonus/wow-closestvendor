# seller-choice Specification

## Purpose
Lets the player see the other known sellers or trainers for a status-window need and pick one to route to, instead of only the one a row click chooses.

## Requirements

### Requirement: Choice list
For a routable row, the addon SHALL list the target a row click would pin, marked as the default, then up to three other eligible targets ordered by straight-line distance from the same search start the row click uses. Each entry SHALL show name, zone and distance in yards. Eligibility SHALL be the same as for the row click, including faction and reputation.

#### Scenario: Default first
- **WHEN** the map preference makes a row click pick a vendor on the player's map that is not the nearest overall
- **THEN** that vendor is first and marked, and the nearest overall follows as an alternative

#### Scenario: At most three alternatives
- **WHEN** six eligible repair vendors are known on the continent
- **THEN** the list shows the default and the three nearest others

#### Scenario: Faction filtered
- **WHEN** a nearer vendor is for the other faction
- **THEN** it is not listed

#### Scenario: Started from an anchor in an instance
- **WHEN** the player is in an instance and the row click would search from the hearthstone point
- **THEN** the list is searched from the hearthstone point and its distances are measured from there

### Requirement: Every routable row takes part
The choice list SHALL be available for every row a click can route: repair, ammo, food, water, pet food, class reagents a vendor sells, profession trainers and sell. Trainer entries SHALL use the same tier rule as the trainer row click. Display-only rows SHALL have no choice list.

#### Scenario: Trainer row
- **WHEN** a profession near its cap has three known trainers that teach the next tier
- **THEN** the list shows those trainers and no trainer that cannot teach that tier

#### Scenario: Display-only row
- **WHEN** a Soul Shard row is shown
- **THEN** it has no choice list

### Requirement: One entry per NPC
An NPC known at more than one place SHALL appear once in the list, at its nearest known place.

#### Scenario: Duplicate records
- **WHEN** the same vendor NPC is recorded at two places on the continent
- **THEN** the list shows it once, at the nearer place

### Requirement: Auctioneer entry
When the auction house setting is on and the player is outside an instance, the list for ammo or a reagent that is not soulbound SHALL include the nearest known auctioneer as one entry, placed by its distance, and SHALL include no other auctioneer. Otherwise the list SHALL hold no auctioneer.

#### Scenario: Auction house on
- **WHEN** the setting is on, the player is outside, and an auctioneer is known for an ammo row
- **THEN** exactly one auctioneer appears in the list, in distance order

#### Scenario: Soulbound reagent
- **WHEN** the reagent is soulbound
- **THEN** no auctioneer is listed

### Requirement: Chevron on the row
A routable row with at least one alternative SHALL show a chevron at its right edge with its own click area, and a tooltip naming the action for that row, for example "Other repair vendors". A row with no alternative SHALL show no chevron. The chevron SHALL dim with the text and icon opacity and SHALL draw no fill or border.

#### Scenario: Alternatives exist
- **WHEN** two eligible repair vendors are known
- **THEN** the durability row shows a chevron with the tooltip "Other repair vendors"

#### Scenario: Only one seller
- **WHEN** only one eligible seller is known for a row
- **THEN** that row shows no chevron

#### Scenario: Dimmed text
- **WHEN** text and icon opacity is 40 percent
- **THEN** the chevron is drawn at 40 percent too

### Requirement: Chevron click opens the list
Only the right-aligned chevron SHALL open the list of alternatives. Clicking the row SHALL route directly. Drag and movement mode SHALL suppress activation.

#### Scenario: Chevron click opens the list
- **WHEN** the player opens the chevron
- **THEN** the current destination stays in place

### Requirement: Picking an entry
The shared picker SHALL wait for Set waypoint and recheck eligibility before routing. Cancel SHALL leave navigation unchanged.

#### Scenario: Picking an entry
- **WHEN** the player confirms a selected seller
- **THEN** the addon routes to that seller and reports the result

### Requirement: Menu control
The seller list SHALL use a searchable shared tracker with fixed actions. Opening a new list SHALL reset search and selection. A failed list SHALL leave the waypoint unchanged and explain how to retry.

#### Scenario: Menu control
- **WHEN** the player filters out a selected vendor
- **THEN** the confirmation action becomes disabled

### Requirement: Picked seller still fits
When the player picks a vendor or trainer entry, the addon SHALL check that it still fits the row: the vendor sells what the row needs now, or the trainer teaches the row's profession. If it does not fit, or the row no longer applies (no ranged weapon, pet or near-cap profession), the addon SHALL pin nothing, leave the waypoint and warning as they are, and say in chat to open the list again.

#### Scenario: Weapon changed while the list was open
- **WHEN** the player opens the arrow seller list, equips a gun, and picks a vendor that sells only arrows
- **THEN** nothing is pinned and chat says to open the list again

#### Scenario: Weapon put away
- **WHEN** the player opens the arrow seller list, unequips the bow, and picks a vendor
- **THEN** nothing is pinned and chat says to open the list again

#### Scenario: Seller still fits
- **WHEN** the player picks a vendor that sells what the row needs
- **THEN** it is pinned as before

### Requirement: Optional seller roles
Closest Vendor SHALL look up NPC roles only through optional NorgannonDB when displaying vendors.

#### Scenario: Optional seller roles on a supported client
- **WHEN** the player opens the relevant control
- **THEN** the label includes a known localized or base role and leaves unavailable roles absent.
