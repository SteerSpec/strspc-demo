# Security Policy

## Supported versions

`strspc-demo` has no release yet. Once it has, security fixes are applied to the latest release only.

## Reporting a vulnerability

**Please do not open a public GitHub issue for security problems.**

Email <security@steerspec.dev> with:

- A description of the issue and why you believe it is a security problem
- Steps to reproduce, or a proof of concept
- The version or commit you tested against
- Any suggested mitigation, if you have one

You can expect an acknowledgement within 5 business days. We will keep you informed as we
investigate, and will credit you in the release notes when a fix ships unless you'd rather stay
anonymous. Please give us a reasonable window to release a fix before disclosing publicly.

## Scope

The demo scripts run `strspc`, `git` and `sed` in a temporary directory, and the `demos` workflow
installs `strspc` from a GitHub release after a checksum check. Findings that are especially
relevant include:

- A demo script or workflow step that writes outside its temporary directory
- Token leakage into logs, recordings or workflow output
- A weakness in how the workflow downloads or verifies `strspc`

## Out of scope

- Vulnerabilities in GitHub itself, or in third-party services
- Vulnerabilities in `strspc` itself; report those in [strspc-CLI](https://github.com/SteerSpec/strspc-CLI)
- Missing hardening that has no demonstrated impact
