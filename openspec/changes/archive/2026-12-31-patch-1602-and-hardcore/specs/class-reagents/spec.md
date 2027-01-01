## ADDED Requirements

### Requirement: No reagents needed with Reagent Economy
While the player knows the WoW Forever perk Reagent Economy, the addon SHALL watch no class reagent: no warning, no status window row and no purchase. Display-only items SHALL stay. An unreadable perk state SHALL count as no perk.

#### Scenario: Perk known
- **WHEN** a mage with the perk knows Arcane Brilliance and carries no Arcane Powder
- **THEN** no question is asked, no reagent row shows and no reagent is bought

#### Scenario: Perk state unknown
- **WHEN** the game cannot say whether the perk is known
- **THEN** reagents are watched as before
