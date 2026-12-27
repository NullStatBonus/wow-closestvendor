## Why

Each addon drew its own toasts, so they could overlap. LibThatThat minor 21 puts the notices of all joined addons in one stack. The status window also let art from other addons show through it.

## What Changes

- Update embedded LibThatThat from 1.0.20 (minor 20) to the 1.0.21 (minor 21) release candidate `c7d377a`.
- Send every Toast notification through shared notices with a stable type, category `supplies` and normal urgency.
- Move a player's old toast place over once per profile. Follow profile switches. Keep test settings apart.
- Mark demos, samples and tests as temporary.
- **BREAKING** Remove the toast opacity, scale, Move and Reset settings and the `appearance.toast.*` keys. A button opens Shared notices.
- Draw the status window in one piece beside other addons.

## Impact

Existing players keep Warning if they use it. A changed toast size or opacity does not move over.

## Before merge

- Replace the release candidate with the published commit and checksum. The candidate refuses sounds that a sound pack registers by number (fixed upstream before release).
- The owner approves the visible changes and checks both clients in the game.
