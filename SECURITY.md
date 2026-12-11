# Security Policy

This repository follows the SteerSpec organization's
[security policy](https://github.com/SteerSpec/.github/blob/b19a02f0811ec833b80e03d777484e5bd024adc1/SECURITY.md).

## Supported versions

Only the latest release of a given major line receives security fixes, as the organization policy states.

## Reporting a vulnerability

**Do not open a public issue, discussion, or pull request for a security problem.**

Report it privately through GitHub: [report a vulnerability](https://github.com/SteerSpec/strspc-demo/security/advisories/new)
(Security → Report a vulnerability). That form is private to you and the maintainers, and it is the only
channel we monitor for security reports.

Include the affected version or commit, the impact, and the smallest set of steps that reproduces the problem.

## What happens next

We aim to acknowledge a report within five working days, as the organization policy states.

## Scope

The demo scripts run `strspc` and standard shell tools (`git`, `sed`, `perl`, `awk`, `cp`) in a temporary directory,
and the `demos` workflow installs `strspc` from a GitHub release after a checksum check. The optional OpenSpec validation runs the `openspec` CLI only when it is already on the PATH; the tutorial README shows how to install it with npm, and neither the scripts nor the `demos` workflow install it. Findings that are
especially relevant include:

- A demo script or workflow step that writes outside its temporary directory
- Token leakage into logs, recordings or workflow output
- A weakness in how the workflow downloads or verifies `strspc`

## Out of scope

- Vulnerabilities in GitHub itself, or in third-party services
- Vulnerabilities in `strspc` itself; report those in [strspc-CLI](https://github.com/SteerSpec/strspc-CLI)
- Missing hardening that has no demonstrated impact
