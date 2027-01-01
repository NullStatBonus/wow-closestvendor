## Decisions

- **Self-Found is read at each click.** `C_PlayerInfo.IsSelfFoundActive` exists on both clients, and a player can end Self-Found. Unknown keeps the player's auction setting.
- **The perk is read in `Reagents.Watched`.** Warnings, purchases, rows and kept items all use that list. The client's SpellEffect table gives the perk a hidden spell for each class, whose masks cover every vendor-sold reagent and no display-only item. Any of the eight spell ids counts. `/cvn find` still finds reagents, because a player may buy them for someone else.
- **The reagent bag counts for supplies only.** ItemSparse marks 67 tracked raw meats and fish as crafting materials, and none of the class reagents. Purchases go to the other bags, so the bag is never room.
- **A refused tracking call keeps the waypoint.** The pin is already on the map. Falling back to chat left a pin that the addon no longer owned.

## Open until the test realm is checked

- Whether the perk spells answer true to `IsPlayerSpell`.
- Whether the game raises an error or stays silent when it refuses tracking, and whether placing the waypoint is also refused.
- Whether the player's own name can be hidden at login. The Profiles page is then locked and character settings stay in use.
