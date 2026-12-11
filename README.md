<div align="center">

<img src="https://steerspec.dev/assets/logo-transparent.svg" alt="SteerSpec logo" width="96" height="96">

# SteerSpec Demos

**Runnable demos that show engineers and safety leads a SteerSpec rule being enforced by the `strspc` CLI.**

<!-- markdownlint-disable MD013 -->
[![CI](https://github.com/SteerSpec/strspc-demo/actions/workflows/demos.yml/badge.svg)](https://github.com/SteerSpec/strspc-demo/actions/workflows/demos.yml)
[![License](https://img.shields.io/badge/License-Apache%202.0-161B22?labelColor=161B22)](LICENSE)
[![Release](https://img.shields.io/github/v/release/SteerSpec/strspc-demo?color=161B22&labelColor=161B22)](https://github.com/SteerSpec/strspc-demo/releases)
<!-- markdownlint-enable MD013 -->

[Demos](#demos) · [Run a demo](#run-a-demo) · [Where to go](#where-to-go) ·
[Governance](#governance) · [Security](#security) · [Community](#community)

</div>

Every demo prints real command output, and its recorded runs are kept in a `runs/` directory beside the script. Each demo is a script that makes and removes its own temporary directory and exits 0 only if [every step behaved as expected](60-second/run.sh), including steps that must be rejected.

## Demos

- [60-second](60-second/): author a rule, publish it, try to rewrite it, and watch `strspc` reject the edit. Timings (script wall time on one macOS machine; excludes the strspc install and typing), logs and a terminal recording are included.
- [openspec-traceability](openspec-traceability/): an OpenSpec spec cites a SteerSpec rule from a versioned realm, and `strspc refs` and `strspc diff` fail when a rule is cited by no spec, when a spec copies a rule instead of citing it, or when a Published rule is edited. Timings (script wall time on one macOS machine; excludes the strspc install and typing), logs and a terminal recording are included. The `openspec` CLI is needed only for the optional validation step.

What SteerSpec does not claim is listed at [steerspec.dev/not-claimed](https://steerspec.dev/not-claimed/).

## Run a demo

Requires `strspc` already installed. Each demo lists any other tools it needs. The first run of a demo needs network access, because [`strspc` downloads schemas that it then caches](https://github.com/SteerSpec/strspc-CLI/blob/v1.52.0/src/cmd/realm_init.go). The openspec-traceability demo needs it on every run, because `strspc refs` fetches the core rules from GitHub ([log](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-network-blocked.log)).

```bash
bash 60-second/run.sh
bash openspec-traceability/run.sh
```

Every demo lives in its own directory with a `run.sh`, a `README.md` and the logs of recorded runs in `runs/`. The [`demos` workflow](.github/workflows/demos.yml) runs every `*/run.sh` against the latest strspc release on each pull request, on demand and weekly. CI passes its read-only GitHub token to the install step, so the `gh` CLI can download strspc, and to the demo step, where `strspc` uses it, when set, to avoid shared-runner rate limits ([token lookup](https://github.com/SteerSpec/strspc-manager/blob/v1.69.0/src/remote/github.go)); the demo itself needs no API key.

## Where to go

| If you want to | Go to |
| --- | --- |
| Run the 60-second demo | [60-second demo](60-second/) |
| Run the OpenSpec traceability tutorial | [openspec-traceability](openspec-traceability/) |
| Read the 60-second demo's measured timings and their limits | [Measured timings](60-second/README.md#measured-timings) |
| Read the OpenSpec traceability timings and their limits | [Measured timings](openspec-traceability/README.md#measured-timings) |
| Re-run the 60-second demo after a new strspc release | [Re-run on each CLI release](60-second/README.md#re-run-on-each-cli-release) |
| Re-run the OpenSpec traceability demo after a new strspc release | [Re-run on each CLI release](openspec-traceability/README.md#re-run-on-each-cli-release) |
| Report a vulnerability | [Security](#security) |

## Governance

Open source software by Consulare.

The copyright holder is named in [NOTICE](NOTICE).

## Security

To report a security issue privately, use [GitHub private vulnerability reporting](https://github.com/SteerSpec/strspc-demo/security/advisories/new) and do not open a public issue. See
[SECURITY.md](SECURITY.md) and the [organization security policy](https://github.com/SteerSpec/.github/blob/b19a02f0811ec833b80e03d777484e5bd024adc1/SECURITY.md) for what to include and what happens next.

## Community

Bug reports and pull requests are welcome.

### Related projects

Part of the [SteerSpec](https://steerspec.dev) ecosystem:

- [strspc-rules](https://github.com/SteerSpec/strspc-rules) — canonical rule format specification
- [strspc-manager](https://github.com/SteerSpec/strspc-manager) — core enforcement engine
- [strspc-CLI](https://github.com/SteerSpec/strspc-CLI) — render, validate, and manage rule files

## License

Apache 2.0 -- see [LICENSE](LICENSE).
