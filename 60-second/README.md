# 60-second demo

A scripted walk-through of one rule being enforced with the `strspc` CLI. Every step runs for real, and the script fails if the rewrite is not rejected. The timings below are CLI time only.

## What it shows

1. Create a git repository and a SteerSpec realm with one entity.
2. Add a rule, promote it from Draft to Published and commit it.
3. Rewrite the Published rule body.
4. Run `strspc diff DEMO.json --base HEAD`. The CLI exits 1 and reports `RD002: rule body is immutable in state "P": supersede the rule to change its body`, together with three bookkeeping errors (RD007, RD009, RD008), because the hand edit did not update the version, timestamp or hash ([a run log](runs/v1.52.0-run2.log)).

The script exits 0 only if all nine steps behave as expected, including the rejection in the last step. A passing run therefore shows the enforcement happened.

## Run it

From the root of this repository:

```bash
bash 60-second/run.sh
```

Requires `strspc` on the PATH (the install is not part of the demo), `git`, `perl`, `awk`, and network access the first time. `strspc realm init` downloads the core schemas from GitHub and keeps them in a local cache. After that the demo also runs offline: `realm init` falls back to the newest cached release and prints a warning ([an offline run log](runs/v1.52.0-offline.log)). This was fixed in [v1.46.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.46.0) for [SteerSpec/strspc-CLI#367](https://github.com/SteerSpec/strspc-CLI/issues/367). When online, `realm init` asks GitHub for the latest core release. No API key is needed.

The script works in a temporary directory that it removes on exit, prints every command with its exit code and elapsed seconds, and prints the total.

## Measured timings

Scenario: strspc from the Homebrew cask (already installed), macOS on Apple silicon, `bash 60-second/run.sh`, three runs back to back with the network available, then one run with the network blocked and one recorded run. The schema cache already held releases from earlier runs on this machine, so run 1 is not a cold-cache measurement. The full output of the four runs in the table is in [`runs/`](runs/); the recorded run is [`60s.cast`](60s.cast).

| Run | strspc | Total reported by the script | Log |
| --- | --- | --- | --- |
| 1 | [v1.52.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.52.0) | 0.66 s | [run1](runs/v1.52.0-run1.log) |
| 2 | [v1.52.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.52.0) | 0.46 s | [run2](runs/v1.52.0-run2.log) |
| 3 | [v1.52.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.52.0) | 0.46 s | [run3](runs/v1.52.0-run3.log) |
| Network blocked | [v1.52.0](https://github.com/SteerSpec/strspc-CLI/releases/tag/v1.52.0) | 0.28 s | [offline](runs/v1.52.0-offline.log) |

All runs exited 0. The slowest single step was `strspc realm init`: 0.37 s in run 1 and 0.18 s in runs 2 and 3. The network-blocked run went through an unreachable proxy, `realm init` took 0.02 s and used the cached schemas. The recording, [`60s.cast`](60s.cast), is a separate run right after the table runs (total 0.44 s).

These figures are CLI time only. They exclude the human's time: typing, and finding these nine commands. `strspc --help` lists this path under "Author a rule and see it enforced (no API key needed)", and `rule add` and `rule promote` print the next step. How long a newcomer takes is not measured. One machine and one scenario were measured; other machines, networks and cold caches may differ.

## Record it

Recordings use asciinema 3.x:

```bash
asciinema rec --overwrite --command "bash 60-second/run.sh" 60-second/60s.cast
```

Without a TTY, asciinema 3.x records in headless mode, which was enough for this script. Inspect the `.cast` file for home directory paths, usernames, machine names and tokens before committing it. Play it back with `asciinema play 60-second/60s.cast`.

## Re-run on each CLI release

Run `bash 60-second/run.sh` after each strspc release, add the new version to the table, and treat a failing run as making any claim built on it stale. The `demos` workflow in this repository also runs the script against the latest release on every pull request.
