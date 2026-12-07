## ADDED Requirements

### Requirement: Legacy sensor timeout
The brake controller SHALL flag a legacy sensor as stale, as required by the SteerSpec rule BRAKE-099.

#### Scenario: Legacy sensor stops reporting
- **WHEN** a legacy sensor stops reporting
- **THEN** the brake controller flags it as stale, as required by BRAKE-099
