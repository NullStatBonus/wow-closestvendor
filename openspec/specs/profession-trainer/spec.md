# profession-trainer Specification

## Purpose
Tell the player when a profession is close to its current tier cap and offer to navigate to the closest known trainer for that profession.

## Requirements

### Requirement: Profession trainer trigger
The addon SHALL ask the player to navigate to the closest known trainer for a profession when the points remaining to that profession's current tier cap are at or below the configured threshold (default 10) and a higher tier exists to learn. The cap SHALL come from the game, not from a built-in table.

#### Scenario: Near the cap
- **WHEN** a profession is at 145 of 150 with the default threshold and a higher tier exists
- **THEN** the player is asked whether to navigate to the closest known trainer for that profession

#### Scenario: Far from the cap
- **WHEN** a profession is at 200 of 300 with the default threshold
- **THEN** no question is asked

#### Scenario: Already at the cap
- **WHEN** a profession is at 75 of 75 and a higher tier exists
- **THEN** the player is asked

#### Scenario: Final tier
- **WHEN** a profession is at 300 of 300 and no higher tier exists
- **THEN** no question is asked

#### Scenario: Unreadable skills
- **WHEN** the game gives no readable skill data
- **THEN** no question is asked and no error is raised

#### Scenario: Artisan next
- **WHEN** a profession is at 220 of 225 and the player is level 35
- **THEN** no question is asked, and clicking its status window row sets no waypoint and says in chat that Artisan is taught by only a few trainers

#### Scenario: Artisan with trainer tiers
- **WHEN** NorgannonDB is installed, a profession is at 220 of 225 at level 35, and a Master trainer for it is known
- **THEN** the question names that Master trainer, even if other trainers for the profession are closer

#### Scenario: Skip a trainer that teaches less
- **WHEN** a profession is at 145 of 150 and the closest trainer is a Journeyman trainer for it
- **THEN** the question names the closest trainer that teaches Journeyman or higher, or one whose tier is not known

### Requirement: Check on every skill change and craft
The addon SHALL check all professions whenever a skill value changes and whenever the player completes a craft, and SHALL ask again on each such event while the condition holds, unless a question for that profession is already open or its waypoint is active.

#### Scenario: Gathering skill-up
- **WHEN** a gathering skill rises and the profession is within the threshold
- **THEN** the question is asked

#### Scenario: Craft without a skill-up
- **WHEN** the player completes a craft that raises no skill and the profession is within the threshold
- **THEN** the question is asked

#### Scenario: Declined, then another event
- **WHEN** the player declined the question and then makes another craft within the threshold
- **THEN** the question is asked again

#### Scenario: Question already open
- **WHEN** a question for the same profession is open and another craft completes
- **THEN** the open question stays and no second one is shown

#### Scenario: Language independent
- **WHEN** the game runs in a language other than English
- **THEN** skill changes are detected by comparing values, not by reading chat text

### Requirement: Profession threshold setting
The addon SHALL persist a profession threshold for the active profile (default 10 points, 0 to 300) and an on/off switch, settable with `/cvn trade <points>`, `/cvn trade on` and `/cvn trade off`, and SHALL ask nothing while the switch is off.

#### Scenario: Custom threshold
- **WHEN** the player runs `/cvn trade 25` and a profession is 20 points from its cap
- **THEN** the question is asked

#### Scenario: Switched off
- **WHEN** the player runs `/cvn trade off`
- **THEN** no profession question is asked

#### Scenario: Out of range
- **WHEN** the player runs `/cvn trade 301`
- **THEN** the setting is unchanged and the addon says so

### Requirement: Known professions only
The addon SHALL only consider a skill line a profession after it has seen that profession's name at a profession trainer window or an open tradeskill or craft window, and SHALL otherwise ignore the skill line.

#### Scenario: Weapon skill
- **WHEN** a weapon skill is near its cap
- **THEN** no question is asked

#### Scenario: Profession learned at a trainer
- **WHEN** the player has opened a Herbalism trainer and Herbalism nears its cap
- **THEN** the question is asked

#### Scenario: Never seen
- **WHEN** a skill line has not been seen at a trainer or a crafting window
- **THEN** it is ignored

### Requirement: No known trainer
When no trainer is known for the profession on the player's continent, the addon SHALL NOT show a question and SHALL say so in chat once per profession per session.

#### Scenario: Nothing learned yet
- **WHEN** a known profession is within the threshold and no trainer for it has been recorded
- **THEN** a chat message names the profession and says how trainers are learned, and no question is shown

#### Scenario: Message not repeated
- **WHEN** the same situation recurs in the same session
- **THEN** the chat message is not shown again

### Requirement: Question text
The question SHALL name the profession, the points remaining and the trainer, and all player-facing text SHALL be localizable.

#### Scenario: Dialog contents
- **WHEN** the question is shown for Mining at 295 of 300 with a trainer named Gelman in Ironforge
- **THEN** the text names Mining, 5 points remaining, and the trainer's name and zone

### Requirement: Trainers are not suggested below the tier's level
The addon SHALL NOT ask about a profession near its cap, nor mark it low in the status window, while the player's level is below the level the next tier requires: 10 for a cap of 75, 20 for 150, and 35 for 225. When the player's level cannot be read, the addon SHALL NOT apply this check.

#### Scenario: Too low for Expert
- **WHEN** a level 15 character reaches 150/150 in Cooking
- **THEN** no trainer question is asked

#### Scenario: Level reached
- **WHEN** the character is level 20 at 150/150
- **THEN** the trainer question is asked

#### Scenario: Level unreadable
- **WHEN** the player's level cannot be read
- **THEN** the profession is treated as before, with no level check

### Requirement: Artisan needs known trainer tiers
When the next tier is Artisan (cap 225) and no trainer tiers are known, the addon SHALL NOT ask, mark the row low or route, because few trainers teach it; a click on that profession's row SHALL say so in chat. When trainer tiers are known (NorgannonDB), Artisan SHALL be asked and routed like the other tiers.

#### Scenario: No trainer tiers known
- **WHEN** no trainer tiers are known and a profession is at 220 of 225 at level 35
- **THEN** no question is asked and the profession row is not marked low

#### Scenario: Trainer tiers known
- **WHEN** NorgannonDB is installed and a profession is at 220 of 225 at level 35
- **THEN** the player is asked as for any other tier

### Requirement: Trainer teaches the needed tier
The trainer chosen SHALL be the closest one that teaches the tier needed: a trainer known to teach less SHALL be skipped, and one whose tier is not known SHALL be used for Journeyman and Expert but never for Artisan.

#### Scenario: Unknown tier for Expert
- **WHEN** Expert is next and the closest trainer's tier is not known
- **THEN** that trainer is chosen

#### Scenario: Unknown tier for Artisan
- **WHEN** Artisan is next and the closest trainer's tier is not known
- **THEN** that trainer is skipped for one known to teach Artisan

### Requirement: Trainer questions end with the place
When the player changes zone or enters an instance while a trainer question asked by a skill change or craft is open, the addon SHALL withdraw that question unanswered. The trainer SHALL be asked about again at the next skill change or craft where questions are allowed. Questions from `/cvn test` and the demo SHALL NOT be withdrawn this way.

#### Scenario: Enter a dungeon with a trainer question open
- **WHEN** the trainer question is open and the player enters a dungeon
- **THEN** the question closes and no trainer waypoint can be set from it

### Requirement: Unlearned profession
The addon SHALL count a profession that is no longer in the player's skills as a skill change. Its trainer waypoint SHALL end at the next readable skill update, as when a profession is no longer near its cap, also when profession warnings are off and on the first skill read of the session.

#### Scenario: Unlearn with a trainer waypoint
- **WHEN** a trainer waypoint for Mining is active and the player unlearns Mining
- **THEN** the waypoint ends at the next skill update

#### Scenario: Warnings off
- **WHEN** profession warnings are off, the player pinned a Mining trainer from the status window, and unlearns Mining
- **THEN** the waypoint ends

### Requirement: Trainer test command
The addon SHALL provide `/cvn test trainer`, which asks the trainer question now for the nearest known profession trainer of the player's faction, whatever the profession skill, tier, threshold or combat state, and SHALL set the destination if the player accepts. It SHALL prefer a trainer for a profession the character knows, and otherwise take the nearest trainer of any profession. Questions from it SHALL NOT be withdrawn by a zone change.

#### Scenario: Test trainer accepted
- **WHEN** the player runs `/cvn test trainer` near a known profession trainer and accepts
- **THEN** that trainer becomes the destination

#### Scenario: No profession known
- **WHEN** the character knows no profession and the addon knows a trainer nearby
- **THEN** the question names the nearest trainer and one profession it teaches

#### Scenario: No trainer known
- **WHEN** no map position is available or no profession trainer is known on this continent
- **THEN** the addon says why in chat and shows no dialog
