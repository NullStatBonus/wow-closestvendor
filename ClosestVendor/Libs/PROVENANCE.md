# Embedded libraries

Upstream: https://github.com/WoWUIDev/Ace3
Commit: ac3d1225037e0dc74e025a72342c0f7824aae147 (master, 2026-10-28; 21 commits after Release-r1403, no newer release tag)
License: Ace3's license, in `LICENSE.txt` (LibStub's public-domain notice is in its source)
Local patches: none. Every file is copied from upstream unchanged.

Don't Do That and KeepThat embed the same commit. When two addons ship one library, the game loads the copy with the highest MINOR, so keeping all three on one commit means each runs on the files it was tested with.

## LibThatThat

**Release candidate. Do not merge or publish this pin.** Replace it with the commit and checksum of the published 1.0.21 release first.

The runtime and license come from [LibThatThat minor 21, release candidate](https://github.com/NullStatBonus/wow-libthatthat/tree/102093382f1b1a2659e2a3e22c52f2cfc0545cc4). Its embed tool generated `Versions.lua` against this folder’s Ace modules. The bundled LibStub loads once. An active newer provider may come from another addon.

## Modules

| Library | MAJOR | MINOR |
| --- | --- | --- |
| LibStub | LibStub | 2 |
| CallbackHandler | CallbackHandler-1.0 | 8 |
| AceConfigRegistry | AceConfigRegistry-3.0 | 22 |

## Why only these

LibThatThat owns presentation. AceConfigRegistry keeps option callbacks available to the shared form bridge. CallbackHandler supports that registry. Both manifests load these modules after one LibStub. No external addon is required.

## Updating

1. Download the upstream tarball for the new commit.
2. Replace each file listed above with the upstream file of the same path. Do not add modules.
3. Update the commit line and every MAJOR, MINOR version above from the new files.
4. Compare against Don't Do That and KeepThat: every file the addons share must have the same hash. Update them in the same round.
5. Run `make test` and `make check`, then open the settings window on Classic Era and WoW Forever.
