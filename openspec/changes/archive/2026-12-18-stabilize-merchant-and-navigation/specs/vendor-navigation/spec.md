## ADDED Requirements

### Requirement: Native route ownership during cleanup
The addon SHALL leave an unreadable slot and tracking unchanged and fall back after explicit placement rejection.

#### Scenario: Player replaces a route during the demo
- **WHEN** the demo temporarily replaces a new player point in the native slot
- **THEN** only the latest player point and tracking state return on stop or finish, without a stale native handle

#### Scenario: Missing getter
- **WHEN** the slot cannot be verified
- **THEN** no clear or tracking change is attempted
