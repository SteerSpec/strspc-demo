# OpenSpec traceability

A scripted walk-through of how a requirement in an [OpenSpec](https://github.com/Fission-AI/OpenSpec/tree/v2.2.0) spec can cite a SteerSpec rule by its ID, and what `strspc` does in CI when that link breaks. OpenSpec plans the change. SteerSpec keeps each rule in a versioned realm. `strspc refs` checks the rule ID each requirement cites, and fails CI when a rule is cited by no spec or a spec copies a rule instead of citing it; `strspc diff` fails it when a Published rule is edited. Every step runs for real, and the script fails if a step that must be rejected is not rejected.

All names are fictional: a realm `com.acmebrakes.demo` for an invented ACME brake controller, with two rules, `BRAKE-001` and `BRAKE-002`.

## What it shows

1. Create a git repository and a realm with two Published rules: `BRAKE-001` (the brake controller applies the brakes within 150 ms of a brake request) and `BRAKE-002` (it reports a fault when a wheel-speed sensor signal is lost). The values are invented for the demo.
2. Copy an OpenSpec project whose two specs each cite one rule by ID, inside a `### Requirement:` block with at least one `#### Scenario:`. `### Requirement:` is OpenSpec's convention, and the scenario is required by OpenSpec's validator: `openspec validate` reports a requirement without a scenario ([`cli-validate` spec at v2.2.0](https://github.com/Fission-AI/OpenSpec/blob/v2.2.0/openspec/specs/cli-validate/spec.md)). A `refs.coverage` entry in `.strspc/config.yaml` names the `BRAKE` entity and the files `openspec/specs/**`.
3. Run `strspc refs openspec --strict` (script step 9). It fails on the archived change, which cites `BRAKE-099`, a rule that does not exist (RF001). Archived changes record history and are not current requirements, so the next run (script step 10) adds `--exclude 'openspec/changes/archive/**'` and passes.
4. Remove the citation of `BRAKE-002` from the brake-fault spec (script step 12). `strspc refs` fails with RF008: `BRAKE-002` is cited by no file of the coverage set.
5. Add a spec that restates the body of `BRAKE-001` instead of citing it (script step 13). `strspc refs` fails with RF007.
6. Rewrite the body of the Published rule `BRAKE-001` (script step 14) and run `strspc diff rules/BRAKE.json --base HEAD`. It fails with RD002 (the body of a Published rule is immutable), together with three bookkeeping errors (RD007, RD009, RD008) because the hand edit did not update the version, timestamp or hash.
7. If `openspec` is on the PATH, run `openspec validate --strict --all` on the copied project (script step 15). The specs pass `openspec validate --strict --all` with OpenSpec v2.2.0 ([run log](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-run1.log)).

The [script](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/run.sh) exits 0 only if all 15 steps behave as expected, including the four that must be rejected, each checked for its diagnostic code. The RF codes are listed in the [`strspc` validation reference](https://github.com/SteerSpec/strspc-CLI/blob/v1.54.0/docs/validate.md#validate-rule-citations) and the RD codes in the [strspc-manager diagnostic codes](https://github.com/SteerSpec/strspc-manager/blob/v1.69.0/docs/diagnostic-codes.json).

## What it does not show

It does not check that the code meets a rule. It checks the links between rules and specs: that each cited rule exists, that no rule is left uncited and that no spec copies a rule body. It makes no statement about a standard or a certification, and the rule texts are invented examples, not real brake requirements. What SteerSpec does not claim is listed at [steerspec.dev/not-claimed](https://steerspec.dev/not-claimed/).

## Run it

From the root of this repository:

```bash
bash openspec-traceability/run.sh
```

From inside `openspec-traceability/`:

```bash
bash run.sh
```

Requires `strspc` on the PATH (the install is not part of the demo), `git`, `perl`, `awk` and `cp`, and network access on every run: `strspc realm init` downloads the core schemas and caches them, and `strspc refs` fetches the core rules the realm depends on from GitHub; with the network blocked, script step 9 fails with RR012 ([log](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-network-blocked.log)). The `openspec` CLI is needed only for the optional validation step; without it, script step 15 prints `openspec CLI not installed: validation skipped`. To include the validation, install OpenSpec v2.2.0 yourself and put it on the PATH for the run. For example, with a private npm prefix:

```bash
npm install --prefix "$HOME/.openspec" @fission-ai/openspec@2.2.0
PATH="$HOME/.openspec/node_modules/.bin:$PATH" bash openspec-traceability/run.sh
```

The script works in a temporary directory that it removes on exit, prints every command with its exit code and elapsed seconds, and prints the total.

## Measured timings

Scenario: strspc [v1.54.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.54.0) installed on macOS on Apple silicon, `bash openspec-traceability/run.sh`, three runs back to back with the network available. Runs 1 and 2 had OpenSpec v2.2.0 on the PATH (script step 15 printed `openspec --version` and ran `openspec validate --strict --all`: 0.24 s in run 1 and 0.17 s in run 2); run 3 did not (script step 15 was skipped, as in CI). The schema cache already held releases from earlier runs on this machine, so run 1 is not a cold-cache measurement. The recorded run is [`openspec-traceability.cast`](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/openspec-traceability.cast), made with OpenSpec on the PATH.

| Run | strspc | OpenSpec | Total reported by the script | Log |
| --- | --- | --- | --- | --- |
| 1 | [v1.54.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.54.0) | v2.2.0 | 2.83 s | [run1](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-run1.log) |
| 2 | [v1.54.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.54.0) | v2.2.0 | 1.86 s | [run2](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-run2.log) |
| 3 | [v1.54.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.54.0) | not installed | 1.71 s | [run3](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-run3-no-openspec.log) |

All runs exited 0. The slowest single step was the first `strspc refs` (script step 9): 1.50 s, 0.88 s and 0.90 s in runs 1 to 3, against about 0.1 s for the later `refs` calls. With the network blocked (an unreachable proxy, [log](https://github.com/SteerSpec/strspc-demo/blob/v0.2.0/openspec-traceability/runs/v1.54.0-network-blocked.log)), that step fails with RR012 because `strspc` cannot fetch the realm's `dev.steerspec.core` dependency from GitHub, so this demo needs network access on every run, not only the first. That blocked run is not a passing run and is not in the table. The recording is a separate run right after the table runs (total 1.74 s).

These figures are script wall time only (strspc, git, perl, cp, OpenSpec when present, and the timer). They exclude the human's time: typing, writing the specs and finding these commands. One machine and one scenario were measured; other machines, networks and cold caches may differ.

## Record it

```bash
asciinema rec --overwrite --command "bash openspec-traceability/run.sh" openspec-traceability/openspec-traceability.cast
```

Inspect the `.cast` file for home directory paths, usernames, machine names and tokens before committing it.

## Re-run on each CLI release

Run the script after each strspc release, add the new version to the table, and treat a failing run as making any claim built on it stale. The [`demos` workflow](../.github/workflows/demos.yml) runs it against the latest release on every pull request, on demand and weekly, without OpenSpec installed.
