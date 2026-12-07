# copied Specification

## Purpose
Define a requirement that restates a SteerSpec rule instead of citing it.

## Requirements

### Requirement: Brake response time copy
The brake controller MUST apply the brakes within 150 ms of a brake request.

#### Scenario: Brake request arrives
- **WHEN** a brake request arrives
- **THEN** the brake controller applies the brakes within 150 ms
