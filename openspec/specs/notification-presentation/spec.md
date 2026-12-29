# notification-presentation Specification

## Purpose
How every notification is shown and heard: one Toast or Warning style, one sound, and the newest request replacing what is on screen.

## Requirements

### Requirement: Per-character notification style
Appearance SHALL offer Notification style: Warning or Toast (default for fresh installs; existing users without a valid saved style retain Warning), saved in the active profile and exposed as `appearance.notification-style` (`warning`/`toast`). The choice SHALL apply to every notification (automatic pins, row clicks, auction-house routes, class reminders and test messages) and preserve notice enabled state, triggers, priority, thresholds, timing, buying and routing.

#### Scenario: Default
- **WHEN** the addon has no existing account or character SavedVariables
- **THEN** Toast is selected and a disabled notice setting remains disabled

#### Scenario: Existing user upgrade
- **WHEN** existing account or character SavedVariables have no valid notification style
- **THEN** Warning is selected; valid saved Warning or Toast choices always remain unchanged

#### Scenario: Toast
- **WHEN** Toast is selected and an enabled notice fires
- **THEN** exactly one toast shows the same target, reason and candidate meaning; no duplicate Warning shows

#### Scenario: Persistent choice
- **WHEN** the style is changed through UI or CLI then the character relogs
- **THEN** the selected style persists and another character retains its own choice

#### Scenario: Interactive questions
- **WHEN** a destination or purchase requires confirmation in either style
- **THEN** the original question and acceptance/cancellation semantics remain intact

#### Scenario: Everything follows the style
- **WHEN** notification style is Warning
- **THEN** automatic-pin, row-click, auction-house, class-reminder and test notifications all show as Warnings; the persistent HUD and confirmation questions remain independent

### Requirement: One notification sound
Every notification SHALL play the notification sound (`remindSound`, default whisper ping) once when it shows; a batch shown on one check SHALL play it once. None SHALL be silent. While the on-screen notice is off, nothing SHALL show and no sound SHALL play; the chat line SHALL remain. A confirmation question is not a notification and SHALL play no notification sound.

#### Scenario: Route notification
- **WHEN** the addon pins a vendor without asking and the notice is on
- **THEN** the notification shows in the chosen style and the sound plays once

#### Scenario: Muted by the player
- **WHEN** the player muted Closest Vendor in Shared notices and a route is pinned
- **THEN** nothing shows, no sound plays and no Warning or toast replaces the notice

#### Scenario: Notice off
- **WHEN** the notice is off and a route is pinned
- **THEN** only the chat line appears, with no sound

### Requirement: Newest request wins
Only one Closest Vendor notification SHALL be on screen, except that Toast reminders from one check SHALL show together with one sound. A new notification SHALL replace any other of its own, live or sample, Toast or Warning, and SHALL NOT remove a notice of another addon. A status window click, a new demo or a preview SHALL first stop any running demo (restoring its previous waypoint) or preview. A click on a demo row SHALL route that row's kind for real.

#### Scenario: Click during a preview
- **WHEN** a sample toast is showing and the player clicks a routable status window row
- **THEN** the sample disappears and the live notification for the click shows

#### Scenario: Automatic route during a preview
- **WHEN** a sample toast is showing and the addon pins a vendor without asking
- **THEN** the live notification replaces the sample

#### Scenario: Click during the demo
- **WHEN** the demo is running and the player clicks a row
- **THEN** the demo stops, its later steps do nothing, and the click routes

### Requirement: Simple notification settings
Notices SHALL start with Style, an example and Show sample; Show notices on screen SHALL be on Home. While Style is Toast, the shared settings SHALL offer place, size and opacity for this addon only or for all compatible addons. While Style is Warning, the shared settings SHALL be hidden and one line SHALL explain that Warning has no appearance or position settings.

#### Scenario: Warning selected
- **WHEN** Style is Warning
- **THEN** the shared notice settings are hidden and the explanation shows

#### Scenario: Toast selected
- **WHEN** Style is Toast and the player changes the size for only this addon
- **THEN** the notices of other addons do not change

### Requirement: Notification sound channel
Closest Vendor SHALL share one optional character channel between preview and actual playback.

#### Scenario: Notification sound channel on a supported client
- **WHEN** the player opens the relevant control
- **THEN** selecting a channel is silent and Play uses the selected channel.

### Requirement: Shared notices
With Toast, every notification SHALL go to LibThatThat's shared notices with a stable untranslated type, category supplies, normal urgency, a five-second time and its sound. The card SHALL name the target in its title and the place, distance and reason in its detail. The chat line SHALL keep the full sentence with any other candidate. Demos, samples and tests SHALL be temporary. The addon's own toast SHALL show only when the active provider has no shared notices.

#### Scenario: Route in combat
- **WHEN** a status window click pins a vendor in or out of combat
- **THEN** one card shows with one sound

#### Scenario: Older provider
- **WHEN** the active LibThatThat has no shared notices
- **THEN** the addon's own toast shows the message at the saved place

### Requirement: Old toast place
Notices SHALL join the shared stack once per profile, at login or when the profile is first used. The place of a toast that the player moved SHALL be kept for **Show in its own group**. A later choice in the Notices tab SHALL win. Notices SHALL follow profile switches. Test settings SHALL use a set of their own and SHALL move nothing.

#### Scenario: Moved toast
- **WHEN** a player who moved the toast logs in after the update
- **THEN** notices show in the shared stack, and Show in its own group brings them back to the old place on the screen

#### Scenario: Later choice
- **WHEN** the player then turns on Show in its own group and logs in again
- **THEN** the notices stay in their own group

### Requirement: Old toast look
The addon SHALL keep a changed toast scale, background opacity and text opacity once per profile for its own group. A changed look SHALL be kept whole and with its place. In the shared stack notices SHALL have the shared look. The old saved values SHALL NOT be changed or deleted. The `appearance.toast.*` keys SHALL keep their names and percent units and SHALL read and write the look that shows now. The chat answer SHALL say when a key changes all compatible addons.

#### Scenario: Changed look
- **WHEN** a player with a toast scale of 150 percent turns on Show in its own group, reloads or switches profiles and back
- **THEN** the notices have that size and other addons keep theirs

#### Scenario: Reset
- **WHEN** the player resets the look and reloads
- **THEN** the old look does not return

#### Scenario: Profile copied, reset or deleted
- **WHEN** the player copies, resets or deletes a profile
- **THEN** its notice settings are copied, start new or are removed with it

### Requirement: Starting look
A new player, a new profile and a reset SHALL start with the Classic theme and 100 percent for size and each opacity. A profile from before 1.18 SHALL keep the Black theme and its status window opacity, also when nothing was saved because it was the old default. Black SHALL stay a choice.

#### Scenario: Update
- **WHEN** a profile from before 1.18 with no saved theme or opacity loads
- **THEN** its theme is Black and its status window background is 80 percent

#### Scenario: New profile or reset
- **WHEN** the player creates or resets a profile
- **THEN** its theme is Classic and size and each opacity are 100 percent

### Requirement: Window theme
The addon's windows SHALL use the theme of the active profile. The theme shared by all compatible addons SHALL stay off until the player turns it on. The status window SHALL follow the theme colors and SHALL keep its own size, opacity and place. A background color other than the default, black, SHALL win over the theme.

#### Scenario: Existing profile
- **WHEN** a profile from an older version loads
- **THEN** its windows are black as before

#### Scenario: Status window
- **WHEN** the player changes the theme, or its size or opacity
- **THEN** the status window changes only its colors

### Requirement: Appearance tabs
Appearance SHALL have four tabs in this order: Theme, Notices, Status window and Sound. Theme and Notices SHALL be LibThatThat's standard tabs. The notification sound SHALL be on the Sound tab. With a provider without the standard tabs, the addon SHALL show its own toast controls.

#### Scenario: Standard tabs
- **WHEN** the player opens Appearance
- **THEN** it opens on Theme, followed by Notices, Status window and Sound

#### Scenario: Provider without the tabs
- **WHEN** the active LibThatThat has no standard tabs
- **THEN** Appearance shows the own toast controls with the saved values
