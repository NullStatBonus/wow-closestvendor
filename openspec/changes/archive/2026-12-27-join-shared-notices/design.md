## Decisions

- `Notices.lua` is the only file that talks to the notice bus. `Toast.lua` and its settings stay as the fallback for a provider without the standard tabs.
- The controller sends the full sentence (chat, Warning) and a card (`type`, `title`, `detail`). A card has one title line and two detail lines, so the other choice stays in chat.
- The notice carries its sound. A muted notice is then silent, and nothing replaces it.
- The newest notification replaces the last one, as before. Reminders of one check are the exception: the stack shows them together with one sound.
- Notices keep the five-second time and normal urgency, so they show in combat as before.
- The library keeps only panels on the screen itself in one piece. The tracker's panel sits inside its own frame, so that frame is flattened and top-level.
- The status window follows the theme colors but keeps its own size and opacity. A background color that the player set wins. Black, the default, follows the theme.
- When any look value changed, the whole old look moves with the place. A value left out would come from the look of all notices. The number shown at once does not move: every group starts at three.
- Copy, reset, create and delete of a profile do the same to its notice settings.
- The old toast text opacity also dimmed icons, so it moves to the text and icon opacity.
- The addon had no own size or opacity for its windows, so no old window look moves to the theme.
- An empty settings table on an account that has the addon is a new character, so it starts with the new look. Any other older profile gets the old defaults written before the new ones fill in.
- `appearance.hud.text-opacity` and `/cvn hud textopacity` still move text and icons together. `appearance.hud.icon-opacity` moves only the icons.
