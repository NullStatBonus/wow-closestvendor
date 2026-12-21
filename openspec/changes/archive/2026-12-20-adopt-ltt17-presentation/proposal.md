## Why

#104 still ships two presentation stacks. Private row access breaks keyboard focus and alternate actions. The owner approved the seven interactive comparisons on 20 December 2026, at #125 commit cedde56f.

## What Changes

Use LibThatThat minor 17 for the HUD, picker, notifications, settings, copy, decisions and merchant review. Remove Ace rendering and redundant native views. Preserve character settings, learned places, test isolation and transaction policy.

## Capabilities

### New Capabilities

### Modified Capabilities

- shared-presentation: require one provider and safe decision ownership.
- settings-interaction: use one registry bridge and window for all routes.
- vendor-trigger: route game settings and slash commands to that window.
- seller-choice: keep keyboard and selection ownership in the library.

## Impact

Both manifests, dependencies, settings, merchant and route presentation, tests and player documentation. No saved data migration or release of the parent PR.
