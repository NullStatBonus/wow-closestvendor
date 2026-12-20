# Closest Vendor 1.15.0 — Presentation review

Issues #104 and #123. Baseline 64f26c6 on top of PR #116. Compared the shipped v1.14.2 ZIP with the branch. The only Lua differences outside libraries were Adapter, Ammo, Controller, Nav and Reagents. No separate destination window, profession-material rows or map companion exists here. Keep #79 and #83 out of scope.

Pinned LibThatThat 7936509d7dabb078616650c8dc34bce7d6d1af1f. Verified runtime SHA-256 822f363a827bfadc4c77bd6a4c52923537e980a40fbecab1ea79f55bebccc2ce. Compare with [UX contract](https://github.com/NullStatBonus/wow-libthatthat/issues/50) and [action states](https://github.com/NullStatBonus/wow-libthatthat/blob/7936509d7dabb078616650c8dc34bce7d6d1af1f/docs/BUTTONS.md). Preview in [review.html](review.html). Owner approval recorded below.

| Surface and host path | Current behavior | Shared API or retained authority | Evidence needed |
| --- | --- | --- | --- |
| UX-6,9 · Commands.Run → Core slash handler → Options.Register, Open, Refresh | Ace tree, Blizzard categories, Home and nested links | NewSettingsWindow, NewForm, NewFieldRow, NewControl, IntegrationPages, NewAbout | Both scopes, compact selector, validation, retry and missing provider |
| UX-2,3,9 · Status.Rows, Visible → Tracker.New, Show, Demo, Buttons → Core choice callbacks | Draw rows, arrow, tooltip, click and selection menu | NewTracker, NewActionMenu, NewStatus, NewWindow | 130-wide rows, focus, wrap, unknown state, fallback |
| UX-2,3,8 · Search.FindItems, Several, SeveralTrainers → Controller.Choices, ChoiceTitle, Pick → Adapter.menu | Search, rank, deduplicate and pin | Keep host data and ranking. Replace direct pin on selection with a fixed waypoint action. Resolve subName via protected lookup at display time | Duplicate names, localized and missing roles, distance changes, invalid selection, cancel |
| UX-1,2 · Ammo.OnMerchant, Reagents.OnMerchant → Core.askPurchase → Adapter.showPopup | Price, quantity, NPC checks, protected confirmation and result | Host-only decisions and Blizzard popup. NewStatus for feedback | #115 guard remains separate. No live trades. Test rejection, partial and delayed outcomes |
| UX-4,5,7,8 · Options.tree → Presentation.Set, Validate, Button → Toast.New, Tracker.New, Move.New, Adapter.playSound | Controls, anchors, cue routing and samples | NewAppearanceEditor, NewSoundPicker, NewNotificationPreview, NewToastStack, NewMove | Explicit play, independent alpha, interruption, two scopes, scale limits and cancel |
| UX-7,8 · Core preview and Controller.Demo, StopDemo → Nav.Set, Clear, ReadGame, SetGame | Route sample and ownership | Keep host waypoint operations. Independent preview stack | Player replacement and cancellation, no sample writes |
| UX-10 · Commands.Run → Core.say, reportText, showReport → Log.New, Report → Report.Show, aceReport, build | Character logging, local messages, copy/edit box fallback | FormatChatLine and NewLogger, NewCopyWindow, LibraryVersions, VersionReport. Retain native fallback | Zero clock, 1,000 entries, UTF-8 selection, replacement, stacked wheel and Escape |
| UX-9,10 · Both TOCs → LibStub and Ace modules | Bundled Ace, no shared presentation provider | Generated Versions.lua and active LTTProvider, minor 15 | ZIP manifest, both load orders, older and newer provider, rollback |

## Evidence by client

| Clauses | Implemented host path and offline evidence on Era and Forever | Native check still owed |
| --- | --- | --- |
| UX-1,2 | Merchant logic and Blizzard confirmation remain in Core. Existing quote tests cover refusal and incomplete quotes. #115 owns transaction changes. | No live trade in this review. |
| UX-2,3 | Core.choiceMenu and Shared.Vendors use NewWindow, NewTracker and NewStatus. Vendor identity survives duplicate names. Selection, filtering, cancel, reuse and confirmation have tests. Native menus remain a fallback. | Verify titles, long names, zone, distance, arrow and waypoint in game. |
| UX-4,5 | Shared.Page uses NewSoundPicker, NewNotificationPreview, NewChoiceCards and NewAppearanceEditor. Toast uses NewToastStack. Existing one-message replacement and timer behavior stays in Toast. Offline tests cover silent edits, explicit requests and None. | Listen for one cue and check channel volume, alpha and overlap. |
| UX-6,7 | Options.Open replaces the standalone Ace dialog with NewSettingsWindow. Adapter registers Blizzard launchers with NewControl. Move uses NewMove. All twelve pages use LTT renderers. Restock uses NewForm actions. Home, Ammo, Reagents, Supplies, Navigation and Advanced bind NewForm rows to registered option callbacks. Tests reject an AceConfigDialog pane on every route. | Check native launcher, combat, focus and dragging. |
| UX-8,9 | Shared forms use exact fields and shared dropdowns. Preview rows ignore clicks. The pinned UI tests exercise compact rows, movement cancellation and seller selection. | Verify color cancellation, keyboard and short-window layout. |
| UX-10 | Report replaces direct Frame and MultiLineEditBox creation with NewCopyWindow. Native text box remains for recovery. Log uses NewLogger and keeps numeric timestamps. Mixed LibStub load order, repeated report opening, legacy data and silence while disabled have automated coverage. | Verify clipboard and report selection. |

The host retains Ace registry registration and change notifications. LTT accepts AceGUI as a dependency for the copy window. [LTT #75](https://github.com/NullStatBonus/wow-libthatthat/issues/75) tracks public registration and launcher helpers. The LTT session received the issue. No host creates Ace widgets or opens an AceConfigDialog. No map companion or Profiles manager was added. Revert the release commit and reload to restore prior UI and library pins together.

## LTT 1.0.15 verification

- Both client manifests load LibStub, LTT and generated Versions.lua before the pinned Ace modules. LTT inventory verified all packaged files and the runtime checksum above. Real 14→15, 15→14 and 15→15 load orders selected 15. A synthetic later minor stayed active in both orders.
- Era and Forever offline checks exercise the HUD, move cancellation, combat clicks, Escape, refresh, an unrelated edit box, vendor search, selection and explicit confirmation. Idle trackers have no key handler. The host disables keyboard capture only when an older tracker attaches a handler at construction.
- The previous Forever core run passed all 11 applicable cards with digest `8dc0150a`. It predates this library pin. The existing browser approval covers the same visual design.
- [LTT #87](https://github.com/NullStatBonus/wow-libthatthat/issues/87) still needs native movement, chat and combat menu checks on both clients. Verify overlapping windows and focus at 100% and 75%. #126 tracks the single-reload plan separately. Purchase checks remain under #115.

## Browser review

Opened [review.html](review.html) in the default browser for owner review. SHA-256 `961fe006e83bc0e3e192de679406992a4a0574dad6ed5dfcf02403b383507ed0`. Scope covers the surfaces above, including optional roles in Other vendors. #124 tracks future independent data.

Chromium exercised all twelve pages with long headings at 340, 580 and 940 px and 510 px viewport height. No horizontal overflow in the main pane. Checked role visibility with the database on and off, missing titles, duplicate identity on reorder, empty filter, Retry, Escape, explicit waypoint, ammo bounds, move interruption, demo replacement, repeated notices, color acceptance, report selection, page recovery and one simulated approval through observation.

Browser data and purchase responses are synthetic. Client providers, protected actions, actual sound routing, native keyboard focus and CheckThat evidence still require separate verification.


## Revised widget review

Owner liked the first design and identified a sound picker mismatch. Revised preview SHA-256 `e44a3d96f67bbd9c7f6a27c54095b39311a8b18e25a509d0ba1a5a7deb7a9e5c`. Superseded by the channel review below.

- Match `NewSoundPicker` on Sound and inside `NewNotificationPreview`. Bind dynamic `Supplies.SoundList`, retain missing keys, use explicit Play and preserve Adapter routing. The baseline has no channel preference. See the revised channel plan below. Browser tests at all three widths verified silent selection, one playback per Play, muted, None, missing and returning packs, disabled samples and width.
- Use `NewChoiceCards` for Toast versus Warning. Keep the on-screen switch independent. Verified Warning and disabled cards in Chromium.
- Check `NewToastQueue` against host expiry rules before use. Keep separate live, sample and move stacks. No existing adjoining panel for `NewCompanionWindow`. Preserve native protected prompts and game actions.
- Verify every applicable widget above against the active library at runtime. Browser controls simulate behavior and cannot establish Lua adoption.


## Sound channel plan

Preview SHA-256 `c6ec9c92e6c124f13fa3b8f9e8b8d590593d4a877cc7e7e27dc86ad698c49cc1` supersedes earlier previews. Owner approved this revision on 2026-12-19 before addon edits. Supersedes the earlier approval notes.

- Follow DontDoThat/Core/Registry.lua and Options/Options.lua for order and IDs. Display Master, Sound effects (SFX), Music, Ambience and Dialog. KeepThat's Options/Appearance.lua supplies the shared picker pattern, muted reason and explicit Play. KeepThat offers only Master and SFX. CheckThat/UI/Sound.lua uses SFX. SellThat has no equivalent picker in the reviewed checkout.
- Bind the same character preference to NewSoundPicker and NewNotificationPreview. Preserve omitted client channel on existing settings. Display Sound effects by default. Opening either page must not write a setting. Pass an explicit choice to both game playback paths for samples and live alerts. Report the effective channel in diagnostics. No fallback playback on a muted channel.
- Follow KeepThat settings check kt.s7.8 for the audible result. Use separate actions on the Closest Vendor feature plan. Verify channel selection without playback and one Play request through offline checks. Use the player check for hearing one cue. Cover all five IDs, unavailable packs, None, muted routes, character isolation and reload in automated tests. Keep channel checks out of the core release plan.
- Chromium verified all five selections, shared state, silent edits, mute recovery, one Play request and character isolation at 340, 580 and 940 px. Browser audio is synthetic. Actual routing on Era and Forever remains unverified.
