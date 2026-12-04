<div align="center">

<img src="https://steerspec.dev/assets/logo-transparent.svg" alt="SteerSpec logo" width="96" height="96">

# SteerSpec Demos

**Runnable demos that show engineers and safety leads a SteerSpec rule being enforced by the `strspc` CLI.**

<!-- markdownlint-disable MD013 -->
[![CI](https://github.com/SteerSpec/strspc-demo/actions/workflows/demos.yml/badge.svg)](https://github.com/SteerSpec/strspc-demo/actions/workflows/demos.yml)
[![License](https://img.shields.io/badge/License-Apache%202.0-161B22?labelColor=161B22)](LICENSE)
<!-- markdownlint-enable MD013 -->

[Demos](#demos) · [Run a demo](#run-a-demo) · [Where to go](#where-to-go) ·
[Governance](#governance) · [Security](#security) · [Community](#community)

</div>

Every demo prints real command output, and its recorded runs are kept in `runs/`. Each demo is a script that makes and removes its own temporary directory and exits 0 only if every step behaved as expected, including steps that must be rejected.

## Demos

- [60-second](60-second/): author a rule, publish it, try to rewrite it, and watch `strspc` reject the edit. Timings (script wall time on one macOS machine; excludes the strspc install and typing), logs and a terminal recording are included.

## Run a demo

Requires `strspc` already installed. Each demo lists any other tools it needs. The first run needs network access, because [`strspc` downloads schemas that it then caches](https://github.com/SteerSpec/strspc-CLI/blob/v1.52.0/src/cmd/realm_init.go).

```bash
bash 60-second/run.sh
```

Every demo lives in its own directory with a `run.sh`, a `README.md` and the logs of recorded runs in `runs/`. The [`demos` workflow](.github/workflows/demos.yml) runs every `*/run.sh` against the latest strspc release on each pull request, on demand and weekly.

## Where to go

| If you want to | Go to |
| --- | --- |
| See a rule enforced in under a minute | [60-second demo](60-second/) |
| Read the measured timings and their limits | [Measured timings](60-second/README.md#measured-timings) |
| Re-run a demo after a new strspc release | [Re-run on each CLI release](60-second/README.md#re-run-on-each-cli-release) |
| Report a vulnerability | [Security](#security) |

## Governance

Open source software by Consulare.

The copyright holder is named in [NOTICE](NOTICE).

## Security

To report a security issue privately, email <security@steerspec.dev> and do not open a public issue. See
[SECURITY.md](SECURITY.md) for what to include and the response timeline.

## Community

Bug reports and pull requests are welcome.

### Related projects

Part of the [SteerSpec](https://steerspec.dev) ecosystem:

- [strspc-rules](https://github.com/SteerSpec/strspc-rules) — canonical rule format specification
- [strspc-manager](https://github.com/SteerSpec/strspc-manager) — core enforcement engine
- [strspc-CLI](https://github.com/SteerSpec/strspc-CLI) — render, validate, and manage rule files

## License

Apache 2.0 -- see [LICENSE](LICENSE).
