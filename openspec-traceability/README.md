# OpenSpec traceability

A scripted walk-through of how a requirement in an [OpenSpec](https://github.com/Fission-AI/OpenSpec/tree/v2.2.0) spec can cite a versioned SteerSpec rule, and what `strspc` does in CI when that link breaks. OpenSpec plans the change. SteerSpec records which versioned rule each requirement cites, and fails CI when a rule is cited by none. Every step runs for real, and the script fails if a step that must be rejected is not rejected.

All names are fictional: a realm `com.acmebrakes.demo` for an invented ACME brake controller, with two rules, `BRAKE-001` and `BRAKE-002`.

## What it shows

1. Create a git repository and a realm with two Published rules: `BRAKE-001` (the brake controller applies the brakes within 150 ms of a brake request) and `BRAKE-002` (it reports a fault when a wheel-speed sensor signal is lost). The values are invented for the demo.
2. Copy an OpenSpec project whose two specs each cite one rule by ID, inside a `### Requirement:` block with at least one `#### Scenario:`, as [OpenSpec requires](https://github.com/Fission-AI/OpenSpec/blob/v2.2.0/openspec/specs/cli-validate/spec.md). A `refs.coverage` entry in `.strspc/config.yaml` names the `BRAKE` entity and the files `openspec/specs/**`.
3. Run `strspc refs openspec --strict`. It fails on the archived change, which cites `BRAKE-099`, a rule that does not exist (RF001). Archived changes record history and are not current requirements, so the next run adds `--exclude 'openspec/changes/archive/**'` and passes.
4. Remove the citation of `BRAKE-002` from the brake-fault spec. `strspc refs` fails with RF008: `BRAKE-002` is cited by no file of the coverage set.
5. Add a spec that restates the body of `BRAKE-001` instead of citing it. `strspc refs` fails with RF007.
6. Rewrite the body of the Published rule `BRAKE-001` and run `strspc diff rules/BRAKE.json --base HEAD`. It fails with RD002 (the body of a Published rule is immutable), together with three bookkeeping errors (RD007, RD009, RD008) because the hand edit did not update the version, timestamp or hash.
7. If `openspec` is on the PATH, run `openspec validate --strict --all` on the copied project. The specs pass with OpenSpec v2.2.0.

The [script](run.sh) exits 0 only if all 15 steps behave as expected, including the four that must be rejected, each checked for its diagnostic code. The codes are listed in the [`strspc` validation reference](https://github.com/SteerSpec/strspc-CLI/blob/v1.53.0/docs/validate.md).

## What it does not show

It does not check that the code meets a rule. It checks the links between rules and specs: which versioned rule each requirement cites, that no cited rule is missing, and that no rule is left uncited. It makes no statement about a standard or a certification, and the rule texts are invented examples, not real brake requirements.

## Run it

From the root of this repository, or from inside `openspec-traceability/`:

```bash
bash openspec-traceability/run.sh
```

Requires `strspc` on the PATH (the install is not part of the demo), `git`, `perl`, `awk` and `cp`, and network access the first time, because `strspc realm init` downloads the core schemas and keeps them in a local cache. OpenSpec is optional: without it, step 15 prints that validation was skipped. To include the validation, install OpenSpec v2.2.0 yourself and put it on the PATH, for example `npm install --prefix <dir> @fission-ai/openspec@2.2.0`. The script works in a temporary directory that it removes on exit, prints every command with its exit code and elapsed seconds, and prints the total.

## Measured timings

Scenario: strspc [v1.53.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.53.0) installed on macOS on Apple silicon, `bash openspec-traceability/run.sh`, three runs back to back with the network available. Runs 1 and 2 had OpenSpec v2.2.0 on the PATH (step 15 ran `openspec validate`, 0.5 s); run 3 did not (step 15 was skipped, as in CI). The schema cache already held releases from earlier runs on this machine, so run 1 is not a cold-cache measurement. The recorded run is [`openspec-traceability.cast`](openspec-traceability.cast), made with OpenSpec on the PATH.

| Run | strspc | OpenSpec | Total reported by the script | Log |
| --- | --- | --- | --- | --- |
| 1 | [v1.53.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.53.0) | v2.2.0 | 2.88 s | [run1](runs/v1.53.0-run1.log) |
| 2 | [v1.53.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.53.0) | v2.2.0 | 1.74 s | [run2](runs/v1.53.0-run2.log) |
| 3 | [v1.53.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.53.0) | not installed | 1.76 s | [run3](runs/v1.53.0-run3-no-openspec.log) |

All runs exited 0. The slowest single step was the first `strspc refs` (step 9): 1.64 s, 0.75 s and 0.79 s; the reason was not investigated. The recording is a separate run right after the table runs (total 1.79 s).

These figures are script wall time only (strspc, git, perl, cp, OpenSpec when present, and the timer). They exclude the human's time: typing, writing the specs and finding these commands. One machine and one scenario were measured; other machines, networks and cold caches may differ.

## Record it

```bash
asciinema rec --overwrite --command "bash openspec-traceability/run.sh" openspec-traceability/openspec-traceability.cast
```

Inspect the `.cast` file for home directory paths, usernames, machine names and tokens before committing it.

## Re-run on each CLI release

Run the script after each strspc release, add the new version to the table, and treat a failing run as making any claim built on it stale. The [`demos` workflow](../.github/workflows/demos.yml) runs it against the latest release on every pull request, on demand and weekly, without OpenSpec installed.
