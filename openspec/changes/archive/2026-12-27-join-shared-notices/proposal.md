## Why

Each addon drew its own toasts, so they could overlap. LibThatThat minor 21 puts the notices of all joined addons in one stack. The status window also let art from other addons show through it.

## What Changes

- Update embedded LibThatThat from 1.0.20 (minor 20) to the published 1.0.21 (minor 21) release `2868f35`.
- Send every Toast notification through shared notices with a stable type, category `supplies` and normal urgency.
- Join the shared stack once per profile. Keep a player's old toast place for **Show in its own group**. Follow profile switches. Keep test settings apart.
- Mark demos, samples and tests as temporary.
- Add the standard Theme and Notices tabs. Keep the `appearance.toast.*` keys. Keep the old toast controls only for an older provider.
- Move a changed toast size and opacity over once per profile. Keep the old saved values.
- Give every settings page the names, order and gaps of LibThatThat's settings standard. Text and icon opacity of the status window become two settings.
- Use the shared gear and close buttons on the status window, settings, debug report and vendor list. Allow sizes from 25 to 250 percent.
- Tell addons that sell, delete or mail items which supplies to keep.
- Follow LibThatThat's command standard: one command list, the same answers and the same clear question in every addon.
- Treat unit values that the game hides in dungeons as unknown.
- Draw the status window in one piece beside other addons.

## Impact

Existing players keep Warning if they use it. Existing profiles keep the Black theme and 80 percent status window opacity. New players, new profiles and resets start with Classic and 100 percent.

## Before merge

- The owner approves the visible changes and checks both clients in the game.
