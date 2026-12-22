## 1. Review

- [x] 1.1 Compare KeepThat’s Profiles controls, defaults and confirmation behavior with Closest Vendor’s settings storage.
- [x] 1.2 Exercise the interactive preview in Chromium at 940, 580 and 340 px.
- [x] 1.3 Obtain owner approval and record the scope and preview hash in the release PR.

## 2. Implementation

- [x] 2.1 Pin LTT 1.0.16, regenerate provider metadata and check both TOCs.
- [x] 2.2 Migrate existing character settings and positions safely. Use shared Default for new characters and isolate test settings.
- [x] 2.3 Add Profiles to both navigation modes. Mount the unmodified LTT NewProfilesPage on every route with read and apply callbacks.
- [x] 2.4 Refresh live settings and cancel stale actions on profile changes. Protect diagnostics and preserve discovery data.

## 3. Verification and release

- [x] 3.1 Add focused tests for migration, sharing, switching, copy, reset, deletion, unavailable libraries and test isolation. Check failures with temporary mutations.
- [x] 3.2 Check the current CheckThat integration contract. Cover both clients offline and reserve in-game steps for native behavior.
- [x] 3.3 Update player documentation, contracts, support output and the feature plan.
- [x] 3.4 Run tests, plan checks and package checks. Verify embedded libraries, mixed minor 15 and 16 loads, idle typing, zero Ace opens and zero stale or cancelled writes.
- [x] 3.5 Prepare specifications, both manifests and the changelog for the release commit.

After archive, commit the change, verify CI including CheckThat offline and pause for validation on Forever.
