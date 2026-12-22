## MODIFIED Requirements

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
