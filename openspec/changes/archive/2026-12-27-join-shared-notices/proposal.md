## Why

Each addon drew its own toasts, so they could overlap. LibThatThat minor 21 puts the notices of all joined addons in one stack. The status window also let art from other addons show through it.

## What Changes

- Update embedded LibThatThat from 1.0.20 (minor 20) to the 1.0.21 (minor 21) release candidate `380bfa1`.
- Send every Toast notification through shared notices with a stable type, category `supplies` and normal urgency.
- Move a player's old toast place over once per profile. Follow profile switches. Keep test settings apart.
- Mark demos, samples and tests as temporary.
- Add the standard Theme and Notices tabs. Keep the `appearance.toast.*` keys. Keep the old toast controls only for an older provider.
- Move a changed toast size and opacity over once per profile. Keep the old saved values.
- Draw the status window in one piece beside other addons.

## Impact

Existing players keep Warning if they use it. Windows stay black until the player picks a theme.

## Before merge

- Replace the release candidate with the published commit and checksum.
- The owner approves the visible changes and checks both clients in the game.
