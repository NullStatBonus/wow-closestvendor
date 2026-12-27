## MODIFIED Requirements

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
Appearance SHALL have three tabs: Notifications, Status window and Sound. Notifications SHALL contain Style, an example and Show sample; On-screen notice SHALL be on Home. While Style is Toast, a button SHALL open the Shared notices window. The addon SHALL NOT offer its own size, opacity or place for notices. The notification sound SHALL be on the Sound tab. While Style is Warning, the button SHALL be hidden and one line SHALL explain that Warning has no appearance or position settings.

#### Scenario: Warning selected
- **WHEN** Style is Warning
- **THEN** the Shared notices button is hidden and the explanation shows

#### Scenario: Toast selected
- **WHEN** Style is Toast and the player presses Shared notices
- **THEN** the shared window for the notices of all addons opens

## REMOVED Requirements

### Requirement: Compact toast presentation
**Reason**: Shared notices draw the card, its size and its place.
**Migration**: An old toast place moves over once per profile. Players set size and opacity in Shared notices.

## ADDED Requirements

### Requirement: Shared notices
With Toast, every notification SHALL go to LibThatThat's shared notices with a stable untranslated type, category supplies, normal urgency, a five-second time and its sound. The card SHALL name the target in its title and the place, distance and reason in its detail. The chat line SHALL keep the full sentence with any other candidate. Demos, samples and tests SHALL be temporary. The addon's own toast SHALL show only when the active provider has no shared notices.

#### Scenario: Route in combat
- **WHEN** a status window click pins a vendor in or out of combat
- **THEN** one card shows with one sound

#### Scenario: Older provider
- **WHEN** the active LibThatThat has no shared notices
- **THEN** the addon's own toast shows the message at the saved place

### Requirement: Old toast place
The addon SHALL move the place of a toast that the player moved to shared notices once per profile, at login or when the profile is first used. A toast that never moved SHALL join the shared stack. A later choice in Shared notices SHALL win. Notices SHALL follow profile switches. Test settings SHALL use a set of their own and SHALL move nothing.

#### Scenario: Moved toast
- **WHEN** a player who moved the toast logs in after the update
- **THEN** notices show at the same place on the screen

#### Scenario: Later choice
- **WHEN** the player then joins the shared stack and logs in again
- **THEN** the notices stay in the shared stack
