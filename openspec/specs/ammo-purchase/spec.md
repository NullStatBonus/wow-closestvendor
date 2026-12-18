# ammo-purchase Specification

## Purpose
Buy ammo at a merchant to fill the quiver or ammo pouch matching the equipped ranged weapon, choosing the item by a per-kind grade mode and limiting the purchase to what the player can afford.

## Requirements

### Requirement: Fill ammo storage at a merchant
When a merchant window opens and a bow, crossbow or gun is equipped, the addon SHALL buy ammo of that weapon's kind (arrows for bows and crossbows, bullets for guns) until the player's quivers or ammo pouches of that kind are full, counting ammo already carried. It SHALL buy nothing for thrown weapons, wands, no ranged weapon, or when the player has no matching quiver or pouch, and SHALL NOT fill general-purpose bags.

#### Scenario: Partly full quiver
- **WHEN** a bow is equipped, the quiver holds 600 of 1000 slots' worth of arrows, and the merchant sells the chosen arrows
- **THEN** the addon buys 400 arrows

#### Scenario: Already full
- **WHEN** the matching quiver is already full
- **THEN** nothing is bought

#### Scenario: No quiver or pouch
- **WHEN** a gun is equipped and no ammo pouch is carried
- **THEN** nothing is bought

#### Scenario: Unmonitored weapon
- **WHEN** a wand or thrown weapon is equipped
- **THEN** nothing is bought

### Requirement: Buy without prompting by default
The addon SHALL buy at once, without a dialog, by default. When the "ask first" setting is on, it SHALL instead show a dialog naming the item, the count and the total price, and SHALL buy only if the player accepts. When buying is switched off, it SHALL buy nothing.

#### Scenario: Default
- **WHEN** a merchant opens with ammo to buy and default settings
- **THEN** the purchase happens with no dialog

#### Scenario: Ask first
- **WHEN** a merchant opens with ammo to buy and "ask first" is on
- **THEN** a dialog shows the count and price, and nothing is bought until the player accepts

### Requirement: Ammo grade selection
The addon SHALL choose which item to buy by a grade mode set separately for arrows and for bullets: "same as equipped" (the default) buys the item in the ammo slot; "best usable" buys the merchant's ammo of the right kind with the highest required level the character meets; "cheapest" buys the lowest price per unit.

#### Scenario: Same as equipped
- **WHEN** Jagged Arrows are equipped, the mode is "same as equipped", and the merchant sells them
- **THEN** Jagged Arrows are bought

#### Scenario: Best usable
- **WHEN** the mode is "best usable", the character is level 30, and the merchant sells arrows requiring levels 1, 10, 25 and 40
- **THEN** the level 25 arrows are bought

#### Scenario: Separate modes
- **WHEN** arrows are set to "cheapest" and bullets to "same as equipped"
- **THEN** a bow buys the cheapest arrows and a gun buys the equipped bullets

#### Scenario: Item not sold
- **WHEN** the chosen item is not sold at this merchant
- **THEN** nothing is bought and a chat line says so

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

### Requirement: Item data not loaded yet
When buying ammo or reagents at a merchant stops because the game has not loaded an item's data, and nothing was asked or bought, the addon SHALL try again when the game reports that one of the missing items arrived (other items loading does not count), up to three times for that visit. Money an earlier purchase at the same visit reserved SHALL NOT be subtracted again on a retry. A purchase that was already asked or made SHALL NOT be repeated, and closing the merchant window SHALL end any retry.

#### Scenario: Data arrives after the merchant opens
- **WHEN** a merchant opens, a reagent's stack size is unknown, and the data arrives a moment later
- **THEN** the purchase question is asked once

#### Scenario: Data never arrives
- **WHEN** the data is still missing after three tries
- **THEN** the addon stops trying for that visit

### Requirement: Ammo purchase question ends with its merchant
The ammo purchase question SHALL use a dialog of its own and SHALL close when the merchant window closes. Yes SHALL buy only if the open merchant still offers the chosen item at the same slot; otherwise it SHALL buy nothing and report no purchase.

#### Scenario: Merchant closed before Yes
- **WHEN** the merchant window closes while the ammo question is open
- **THEN** the question closes and nothing is bought

#### Scenario: Different merchant
- **WHEN** Yes is answered while a merchant offers a different item at that slot
- **THEN** nothing is bought and no "Bought" line is printed

### Requirement: Ammo grade fallback
If the grade mode finds no item, or the equipped ammo is unknown, the addon SHALL fall back to the equipped item, and if the merchant does not sell that either, SHALL buy nothing and say so in chat.

#### Scenario: Equipped item not sold either
- **WHEN** neither the mode's item nor the equipped item is sold at this merchant
- **THEN** nothing is bought and a chat line says so

### Requirement: A later Yes buys only what is still needed
When the player answers Yes to the ammo purchase question, the addon SHALL read the room in the quivers or pouches and the money again and buy only what still fits and can be afforded, never more than the question named. When nothing is needed any more it SHALL buy nothing and print no "Bought" line.

#### Scenario: Bought by hand before Yes
- **WHEN** the question offers 400 arrows and the player buys 300 by hand before clicking Yes
- **THEN** Yes buys only the room left, at most 100 arrows, and the chat line names that amount and its cost

#### Scenario: Already full at Yes
- **WHEN** the quiver is full by the time the player clicks Yes
- **THEN** nothing is bought and no "Bought" line is printed

### Requirement: Required level not loaded yet
In "best usable" mode, an offered ammo item whose required level the game has not loaded SHALL count as item data not loaded yet. Even when a lower grade or equipped fallback is cached, the addon SHALL buy nothing, say nothing in chat, and try again when that item's data arrives, as for any item data not loaded yet.

#### Scenario: Level arrives after the merchant opens
- **WHEN** the mode is "best usable", the only arrows offered have a required level not loaded yet, and the data arrives a moment later
- **THEN** the purchase is made (or asked) once, with no "does not sell" line before it

#### Scenario: Two matching grades
- **WHEN** a higher grade loads after a usable lower grade
- **THEN** the addon SHALL wait and select the highest usable grade once
