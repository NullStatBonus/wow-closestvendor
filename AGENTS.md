# Closest Vendor

## Documentation

When player-visible behavior, a setting, or a command changes, update the supporting docs in the same change.

- Cover affected features, settings, commands, and “Good to know” limits in `README.md`, `docs/guide.md`, `docs/commands.md`, and `docs/faq.md`.
- Keep the shared documentation style across the addon suite: `# <Addon> — <Page>` H1, banner image, bold `·`-separated nav bar (`Overview`, `Player Guide`, `Commands & Settings`, `FAQ & Troubleshooting`, `Changelog`, with the current page bold and unlinked), `---` divider, and sentence-case H2/H3 headings. Keep `docs/listing.md` in the `# Store listing` (`## Fields` table + `## Description`) format.
- Update the CurseForge/Wago text in `docs/listing.md`. Update its summary when the headline behavior changes.
- Update the in-game plan that covers the change (`plans/closestvendor*.yaml`, see CheckThat below) with the relevant checks.
- Document every new setting in `docs/commands.md` (and `README.md` if headline) and include its value in the debug report.
- The report header is built by `reportText` in `ClosestVendor/Core.lua`.
- `tests/test_readme.lua` checks the command list and limits in `docs/commands.md`.

## Addon UX

Before changing a screen, audit the current player task, failure states and cues worth keeping. Review an interactive HTML example with representative data and get owner approval before changing visuals. Use public LibThatThat controls for addon presentation. Keep data, decisions and protected actions in the host. Request missing reusable capabilities upstream.

Keep the vendor HUD readable in motion. Use a compact title and unboxed gear. Distinguish low supplies in words and color. Test the secondary picker, Shift-drag, movement cancellation and typing in chat with the tracker open.

Keep Home first, then feature pages, optional Advanced, Profiles and About. Use the shared Profiles page. Match the active profile label to its header without changing stored keys. Group distinct tasks with quiet ruled headings. Fit controls to labels, place related actions left to right and wrap when needed. Keep icon actions unboxed unless explicitly requested. Test the affected flows at narrow and wide sizes on Era and Forever. Start with `tests/ct/test_tracker.lua`, `tests/ct/test_shared.lua` and `tests/ct/test_profiles.lua`.

Maintainers with a local `wow-addon-ux` checkout can consult **Other addons, Settings and Profiles** in `guide/index.html` and run `python3 "${WOW_ADDON_UX:-$HOME/projects/wow-addon-ux}/check.py" ClosestVendor` from this repository for Settings changes. This is optional. Keep all required guidance and tests here. Never require that checkout for builds, CI or review. Capture cross-addon decisions there when available and carry each approved rule into the affected host tests.

## Testing

- Cover each new behavior with a focused test. Confirm it fails for the intended reason before the fix and passes after it. If the code already exists, temporarily break the behavior to confirm the test catches it.
- See “Testing by development stage” for when to run each suite. Once behavior and output formats settle, run the affected callers together and each affected end-to-end workflow once. Reuse passing results until a relevant input changes or a failure needs investigation.
- For client comparisons, select the UI sources explicitly and confirm which providers loaded on Era and Forever. Check exit codes and fresh outputs. Keep timed benchmarks separate from competing workloads.
- If `make test` skips CheckThat, report the unit result and keep integration pending until `make test-ct` on both clients and `make plan` pass. Count those checks when supplied by `make integration`. Keep `make check` for packaging and versions.
- Defer a required local check to CI only when a push hook confirms a single non-release feature branch and the target requires a PR with that check on the current merge candidate. Keep local checks for direct pushes to `main`, releases, tags and any unconfirmed or mixed destination.
- For UI changes, check the affected flow on Classic Era and WoW Forever with CheckThat `--confidence`.
- Keep owner approval for new visual designs. Save live-only checks for the playtest. Follow Testing by development stage.
- Keep player steps short and few. Give each step one player action (`action`), then an `expect` that states the result in words a player understands. Put the log line that proves it in `assertions` (or `reviewer` while it is a player step). Never ask the player to read or interpret a log line. Log a distinct line for each behavior the step verifies.
- Give only essential setup before the action, but name everything the check depends on: a profession, an installed addon, and turning on debug logging followed by `/reload`. Avoid old versions, disabled addons, and staged characters or items.
- Verify the result from debug logs or saved variables wherever possible. Add missing evidence in the same change.
- Keep raw saved variables and debug output out of Git. Anonymize any fixture derived from them.
- Each module has a `tests/test_*.lua` file.
- Plain Lua logic gets a luajit unit test there. Behavior that needs the whole addon (load order, events, saved variables across a reload, combat, both clients) gets a ct test in `tests/ct/test_<area>.lua`. Run them with `make test-ct`, or one with `ct test ClosestVendor --tests tests/ct --name <text> --client era`.
- In a ct test, take a mock from a recording (`{ recording = "..." }`, `--recordings`) when one exists, and put a `-- covers: <Requirement name>` comment above each test that proves a requirement.
- Use only the commands the check needs, usually `/cvn debug on` and `/reload` before the first check and `/reload` at the end. Verify saved data in `ClosestVendorCharDB`. Mark destructive steps optional and identify behavior with no in-game check.

## CheckThat

CheckThat integration: doc 12, api 5, plan 6, offline 11, ctx 11

- Use the contract from the same release tag or review commit as the toolkit. To update the integration, follow https://raw.githubusercontent.com/NullStatBonus/wow-checkthat/main/docs/agent-integration.md.
- Before any change to `ClosestVendor/CheckThat.lua`, a plan or a ct test, fetch that file and compare its `ct-integration` block with the stamp above. If any number there is higher, follow its Procedure first.

CheckThat runs the in-game test plans. Write plans with the `/ct-test-plan` skill and read finished runs with `/ct-verify`. Install the skills once with `make install-skill BIN_DIR=$HOME/bin` in the CheckThat checkout, so `ct <command>` works from this repository. Never point ClosestVendor's files at a CheckThat checkout. CheckThat's docs are the contract: `docs/debug-logging.md`, `docs/features.md` ("Facts from other addons", "Entry points", "Automatic steps", "Unit-test checks") and `docs/authoring-plans.md`.

- **The plans live here.** `plans/closestvendor.yaml` (core; sections s0 to s9) is the plan of record and the release gate, and runs before each release on both clients. A feature gets its own feature plan, `plans/closestvendor.<feature>.yaml`, when the feature is built or changed: it goes deep on that feature, runs then, and is not part of the release gate. A new feature plan takes a section range from s30 on (s10 to s29 belonged to the removed ui and addons plans and stay retired), and joins `PLANS` in `tests/test_plan.lua` and the `Makefile`.
- **The core plan is the foundation.** It proves the systems that everything else depends on, with one ordinary character: any class and level, no profession, in a capital beside a vendor and a profession trainer. The systems are real game reads, event wiring from a real threshold, search for the closest vendor or trainer, the waypoint on each client, learning and persistence across `/reload`, and a clean load. It also checks that the status window shows the low Bag space row. A step that needs a class, a profession, a dungeon, a fight or another addon never goes in the core plan: it goes in a feature plan, an offline step or a unit test (`tests/test_plan.lua` enforces this). In the core plan, the action text is one player sentence with no slash command, and no step only puts a setting back. Change a plan in the same change as the log line, fact or entry it matches. Each plan starts with its own setup section: a version step (`entry.version`, `op: ge`), then Lua errors and debug logging with one `/reload` (the CheckThat run turns test settings on); each ends with the no-Lua-error step, which runs `/cvn testsettings off` first. The plans run under test settings, so a tester's own settings neither fail a step nor get overwritten by a Run command. Step `cv.s<N>.<M>` is "test plan check N.M", unique across the plans. Never renumber or rename a step id: add a new step at the end of its section, and never reuse the id of a removed step.
- **Keep each plan under 25 steps.** A plan checks only what the unit tests cannot: real game data and events, end-to-end wiring, drawing, sound, other addons and saved variables across `/reload`. Logic a unit test proves gets no plan step. A plan that would reach 25 steps is split into another plan with its own section range. Each step is one player action; a step that needs a class, a profession or an addon says so and asks the player to press Skip otherwise. Section intros are not on the card, so each step carries its own setup. Plans run under test settings, so no step exists only to put a setting back.
- **Prefer automatic steps.** A check proven by a log line, a fact or an entry is an `auto: true` step. Keep a player step only for what the log cannot show: drawing, sound, position, feel. Each player step follows the Testing rules above.
- **Log lines.** Each behavior a plan checks writes one line at its decision point with the values that prove it. Log refusals and skips too, mark failures `FAILED:`, log toggles in both directions, and keep the wording stable: a reworded line is a plan change. Assert the literal text in the source (`pattern` with `%d`/`%a` for values, or `contains` on the literal part); do not retag lines to please `ct lines`. Never log character names or chat text.
- **Facts.** Report a value with `ns.CheckThat.Report(key, value)` once, where the code decides it, never in a loop or an update handler. Report numbers as numbers.
- **Entries.** Expose pure functions a plan should call with `CheckThat.Entry`, registered at `PLAYER_LOGIN` from `start()`, never at file scope. Each is side-effect free and returns scalars of at most 100 characters, never a character name. Cover them in the plan's `offline:` block, with only the cases a unit test cannot prove: real load order, saved variables, timers and the client's surface.
- **One integration file.** All CheckThat calls sit in `ClosestVendor/CheckThat.lua`, which reads the `CheckThat` global only through `A.checkThat()` and guards each call, so ClosestVendor works when CheckThat is missing or old. It registers at `PLAYER_LOGIN`, which works in any load order, so `OptionalDeps: CheckThat` is not needed. `make test` and `make check` never need CheckThat.
- **Before a tester runs a plan:** Run the integration contract’s Verify commands on each plan. `make plan` runs `ct validate --strict --addon-src ClosestVendor`, `ct compile` (to `build/<plan name>.ct`), `ct replay-flow`, `ct lines --addon-src ClosestVendor --strict` and `ct offline --client both` (the offline block at `level: 11`, once with each TOC in `tocs`) on each plan, and stops at the first failure. Then review the plans against what the card shows. Fix every finding. Read each run back with `ct collect --plan <plan file> --dest evidence` (kept out of Git) before asking for more in-game steps.
- **Plan handoff.** Map new and revised cards in a sibling review JSON file. Link the actual commands, checks, prerequisites and player observations. Before handoff run `ct check-plan` with both pinned UI sources. For the presentation plan use `make review-presentation` after `make plan`. This stages the scenario outside the addon package. Hold the handoff on failure.
- **Contracts.** A new log format, saved variable, entry or fact key goes in `docs/contracts.md` and in each plan's `logs:` block. Mark a line or entry that no plan step checks "Diagnostic, no plan step".
- **Stay in this repository.** Run the tools; do not edit, create or leave files in CheckThat's. Write temporary copies only to the session scratchpad and delete them. When CheckThat lacks something, file an issue (`gh issue create -R NullStatBonus/wow-checkthat`) and note it in the change, instead of patching locally.

## Conventions

- **Game calls live in `Adapter.lua` only.** Every function the game provides is read there, guarded and in `pcall`, returning nil when missing; nothing else calls `C_Map`, `C_Container`, unit or inventory functions. Unknown data is nil, never 0 or false. One exception: `Nav.lua` receives the `C_Map`, `C_SuperTrack` and `UiMapPoint` tables from `A.navApi` and calls them, each call guarded and in `pcall`; this keeps waypoint logic testable with fake tables.
- **Logic is plain Lua.** `Triggers`, `Professions`, `Search`, `Discovery`, `Controller`, `Commands`, `Nav` and `Log` have no game globals, so they run under `luajit tests/run.lua`.
- **Every player-facing sentence is `L["The whole English sentence"]`.** No concatenation, no variable keys, and `say(L["..."])` rather than `say("...")`. `tests/test_locale.lua` enforces this. See `docs/localization.md`.
- **New files go in both TOC files in the same order** (`make check` fails otherwise). The `Locales` files load first.
- **Chat text** never contains a raw `|`; `Core.lua` doubles it.
- Choose game API code paths by checking whether the function exists, never by the client's name.
- Persistent visuals default to a pure black background, with a user-selectable color. Draw no fill, border, or texture at zero opacity. Keep text and icons dimmable and avoid bright fixed-position fills.
- For each new UI control or screen, check Blizzard UI source and popular addons for an established pattern. Use a standard control when available. If a custom control is necessary, keep the standard fallback where the custom control is unavailable.

## OpenSpec, Git, and releases

- Follow the matching workflow under `.claude/skills/`. The archive procedure is in `.claude/skills/openspec-archive-change/SKILL.md` (`/opsx:archive` in Claude Code).
- Bump the version once per OpenSpec change when its specs are applied to `openspec/specs/` during sync or archive. If `/opsx:sync` already set the version, keep it at archive. Exception: a change that touches only files the package leaves out (the `ignore:` list in `.pkgmeta`, such as `plans/`, `tests/`, `tools/`, `docs/` and `openspec/`) gets no version bump, no tag and no CHANGELOG section; it ships with the next addon release.
- Set the same `## Version:` in `ClosestVendor/ClosestVendor_Vanilla.toc` and `ClosestVendor/ClosestVendor_Camelot.toc`. These are the only files that hard-code the addon version.
- Before 1.0, bump minor for a new capability or player-visible feature and patch for a fix or modification to existing behavior. From 1.0 onward, follow semantic versioning. Breaking saved settings or data requires a major bump from 1.0 onward.
- Archive before committing, pushing, or opening a PR for the change. Keep the code, synced specs, archive, version bump, and matching `## X.Y.Z` changelog section in the same commit. Name the new version in the commit message. A change still active in `openspec/changes/` is ineligible for commit.
- Write `CHANGELOG.md` at archive. Order entries by `New:`, `Changed:`, `Fixed:`, and `Removed:`. Bold the main item. For each fix, say what players saw before. Write one short line per entry in ASD-STE100 Simplified Technical English. Use active voice, simple tenses, common words, one fact per sentence, and at most 20 words per sentence. Describe what players see. Put settings-page, debug-report, and implementation details in the README.
- To publish, tag the archive commit `vX.Y.Z`, matching the TOC version, and push the tag as described in `docs/publishing.md`.

## Completion summary

- Start the final message of a finished change, review or investigation with a summary of at most five sentences, in ASD-STE100 Simplified Technical English.
- Give the result, how you verified it, the main risk, what stays open and what the author must decide. Skip what does not apply.
- Put any full report or draft after the summary, uncut.

## Jev judgments

- When the evidence leaves a cause unclear (plan or addon fault, addon or fake client drift), ask a Jev tool if one is available, at any point in the work.
- Report the answer with its probability. Below 0.8, the cause is unknown: look for more evidence or say so. For a "no", use 1 minus the "yes" probability.
- Tests, log lines and `ct.py` results outrank Jev.
- Send only the excerpt the question needs, without character names. Never send API keys, whole saved variables files or evidence folders.
- Never call Jev from an addon's code, tests, tools or build scripts. Their results stay deterministic.

## Testing by development stage

- **During development, run FOCUSED tests only.** Use `make test-fast FOCUS=...` or the smallest relevant test command. Exercise affected player flows on both simulated clients. Do not run exhaustive suites on intermediate edits, saves, pushes or playtest installs.
- When the code is complete, use CT Visual in a browser to test the affected vendor controls on Era and Forever.
  Verify the changed state, clipping, overlap and expected interaction. HIGH confidence never waives this.
  Fix defects and recheck affected cases. Missing, failed or incomplete browser checks block playtesting.
- After direct and visual checks pass, prepare the final build for an authorized install on both clients.
- `make ci` runs routine units, package checks and startup smoke. It leaves full client and plan checks pending.
- After owner playtest approval, open the PR. Account for the full suite once per piece of work.
  PR CI runs `make ci`. After required local checks, run only missing integration work
  on the test host over SSH. Use `make integration` when both `make test-ct` and `make plan`
  are missing, or just the missing target. Manual CI covers both. Never mirror an active run.
  Reserve `make test-full` for a required standalone run without equivalent coverage or an explicit request.
- Record the commit, results and any skips in the PR. Before a broad run, name the missing
  gate or explicit request. Rejoin pending jobs. Reuse passing results only for matching
  inputs and pins where allowed. Keep independent local requirements and push safeguards.
- Do not repeat the full suite for pushes, merges or fixes. Confirm the selected cases ran,
  preserve the exit status and recheck only failed or affected cases before returning to CI.
  Profile a timeout at the original limit. Preserve assertions, coverage and timeouts unless approved.
  Get fresh playtest approval for player-facing fixes.
  When the full result and required CI are green, ask for separate merge approval.
- For work with no playable changes, keep the applicable checks and approvals. Skip the game install and playtest.
- Before a release tag, require a passing `make verify-release` record for the exact clean commit.
  Reuse a valid record. Join an active run. Otherwise run it once. A missing or failed result blocks the tag.
  A playtest, PR or merge alone never requires release verification.
