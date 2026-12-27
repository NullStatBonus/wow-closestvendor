## Decisions

- `Notices.lua` is the only file that talks to the notice bus. `Toast.lua` stays as the fallback for a provider without `RegisterNotices` and has no settings.
- The controller sends the full sentence (chat, Warning) and a card (`type`, `title`, `detail`). A card has one title line and two detail lines, so the other choice stays in chat.
- The notice carries its sound. A muted notice is then silent, and nothing replaces it.
- The newest notification replaces the last one, as before. Reminders of one check are the exception: the stack shows them together with one sound.
- Notices keep the five-second time and normal urgency, so they show in combat as before.
- The library keeps only panels on the screen itself in one piece. The tracker's panel sits inside its own frame, so that frame is flattened and top-level.
