# strspc-demo

Runnable demos for [SteerSpec](https://steerspec.dev) and the `strspc` CLI. Each demo is a script that prints real command output, makes and removes its own temporary directory, and exits 0 only if every step behaved as expected, including steps that must be rejected.

## Demos

- [60-second](60-second/): author a rule, publish it, try to rewrite it, and watch `strspc` reject the edit. Timings, logs and a terminal recording are included.

## Run a demo

Requires `strspc` already installed. Each demo lists any other tools it needs. The first run needs network access, because `strspc` downloads schemas that it then caches.

```bash
bash 60-second/run.sh
```

Every demo lives in its own directory with a `run.sh`, a `README.md` and the logs of recorded runs in `runs/`. The `demos` workflow runs every `*/run.sh` against the latest strspc release on each pull request.

## License

Apache-2.0, see [LICENSE](LICENSE).
