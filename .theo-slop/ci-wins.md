# CI execution time

## One candidate for the pinned image loop

The five builds at `.github/workflows/ci.yml:29-31` use distinct tags.
Running them concurrently in the same job saves **44.539 seconds** in
one warm-cache comparison in the Codex Cloud VM.

| Workers | Wall seconds | Passing versions |
| ---: | ---: | ---: |
| 1 | 75.072 | 5 |
| 5 | 30.533 | 5 |

Reproduction in the temporary build context described in `baseline.json`,
with all five images cached and rootless Docker on five available CPUs:

```bash
for p in 1 5; do
  time printf '%s\n' 1.3 1.4 1.5 1.6 1.8.2 | xargs -P "$p" -n1 sh -c 'make test TAG=ci-$1 JQ_VER=$1 > "$1.warm" 2>&1' sh || exit $?
  grep 'passed' *.warm
done
```

Timing includes Docker builds and smoke checks. It excludes queue wait,
checkout and lint. This single comparison cannot predict cold GitHub runner
savings. Verify concurrent downloads, memory use and failure reporting on
a cold runner before changing the workflow. Preserve a failing job status
if any version fails.

## Other checks

The job already cancels superseded runs per ref and has a 15-minute
timeout. Each version has a distinct checksum and test target. Docker
reuses the apt layer across versions because version arguments follow
that layer. Cross-run cache import and export costs are unmeasured.
No Nix or Cargo work, forced single-job compiler settings, duplicate image
targets or source-built CI tools appear in the workflow. Checkout uses
the release tag `actions/checkout@v7.0.1` listed in `actions.lock`.
