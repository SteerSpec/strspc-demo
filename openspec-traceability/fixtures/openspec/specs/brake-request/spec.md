# brake-request Specification

## Purpose
Define how the ACME brake controller responds to a brake request from the driver or from the stability controller.

## Requirements

### Requirement: Brake response time
The brake controller SHALL respond to a brake request within the time limit set by the SteerSpec rule BRAKE-001.

#### Scenario: Driver presses the brake pedal
- **WHEN** the driver presses the brake pedal
- **THEN** the brake controller applies the brakes within the limit set by BRAKE-001
