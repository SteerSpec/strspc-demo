# brake-fault Specification

## Purpose
Define how the ACME brake controller reports a fault when a wheel-speed sensor stops delivering a signal.

## Requirements

### Requirement: Wheel-speed sensor fault report
The brake controller SHALL report a fault when a wheel-speed sensor stops delivering a signal.

#### Scenario: Wheel-speed signal is lost
- **WHEN** the signal of a wheel-speed sensor is lost
- **THEN** the brake controller reports a fault
