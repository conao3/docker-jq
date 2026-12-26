# Independent review of 88436786c185d920a55f9aa656e6f21d58ed2041

One finding survived, two were disproved as actionable changes and none
were vetoed. The audit commit changed only .theo-slop files relative to
22e6bd6f343806de57a9f718463fb141b0eb5c00.

## T2 survived - the smoke suite misses loss of forced color

README.org promises forced color and a plain output override via `-M`.
Dockerfile supplies `-C` through ENTRYPOINT and `.` through CMD. Passing
`.` explicitly replaces only CMD. Both captures in tests/smoke.sh:16-22
therefore lose color together. The separate field assertion requests
plain output, so it cannot catch this regression either.

I verified the official jq 1.8.2 Linux amd64 binary against jq-checksums.txt
and copied it into two local debian:trixie-slim images at /usr/local/bin/jq.
Both used the production CMD. Only the second omitted `-C` from ENTRYPOINT.
For each image I piped `100` with a newline to `docker run -i --rm IMAGE`,
inspected stdout with `od -An -tx1` and ran `bash tests/smoke.sh IMAGE 1.8.2`.

| Image | Stdout bytes in hex | Suite exit |
| --- | --- | --- |
| Control | 1b 5b 30 3b 33 39 6d 31 30 30 1b 5b 30 6d 0a | 0 |
| Without -C | 31 30 30 0a | 0 |

The defect is in the test. The production image emitted color. A future
test can check the existing default capture for an ANSI color sequence
without hardcoding a palette. Keep the identity comparison and the exact
plain output assertion. This experiment covered only the default version.

## T1 disproved - Travis is inactive

The control image returned 100 for `.version` and null for `.missing` on
`{"version":100}`. Both exited 0, confirming the weakness in .travis.yml:9.
However, the Travis v3 endpoint `https://api.travis-ci.com/repo/conao3%2Fdocker-jq`
reported `active: false`. GitHub reported zero commit statuses and two
successful GitHub Actions image checks on the base commit. That job calls
`make test`, which runs tests/smoke.sh and rejects any field result other
than 100. Editing the inactive pipeline would add no current coverage.

## D1 disproved - no missing version

A direct diff of the non-comment checksum keys against the workflow loop
was empty. Both enumerate 1.3, 1.4, 1.5, 1.6 and 1.8.2 in order, covering
all README versions. A new row alone would leave the literal loop unchanged,
but no current pin is skipped. The Dockerfile uses pins for default downloads
and also supports explicit digests. Asset selection handles real differences
in release filenames. Changing CI selection now would address hypothetical drift.

## Other leads and safeguards

The single warm-cache comparison in ci-wins.md gives 75.072 / 30.533 = 2.46x.
It used a modified build context and cached images. No independent cold-run
result establishes that gain for the hosted job. Exclude this separate lead
from the three audit verdicts. The runtime calls upstream jq directly and
10wh.md supplies no benchmark pairs. No runtime optimization qualifies.

No child sleeps occur in the test or CI paths. The download timeouts and
job timeout are limits, not sleep targets. Preserve all image arguments,
stdin, exit codes, build overrides, Make targets and smoke script arguments.
No workflow or actions.lock change is needed.
