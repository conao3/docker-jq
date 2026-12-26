# Stage 1 audit

Base `22e6bd6f343806de57a9f718463fb141b0eb5c00`. The inventory in
`audit.json` covers the complete build, test, CI and usage files.
Three findings await independent review. No deletion is proposed.

| ID | Evidence | Independent check |
| --- | --- | --- |
| T1 | The Travis pipeline at `.travis.yml:9` checks only exit status. A wrong field can produce `null` successfully. | Confirm whether Travis still runs. Compare with the explicit numeric assertion in `tests/smoke.sh`. |
| T2 | The default and explicit identity checks at `tests/smoke.sh:16-22` share the entrypoint. Matching plain output satisfies both even though the README promises forced color. | Omit `-C` in a disposable image and check whether the suite detects the missing ANSI escapes. |
| D1 | The CI loop duplicates the version column in `jq-checksums.txt`. Both contain the same five versions today. | Check whether a new pin automatically enters the CI loop. The Dockerfile's separate asset mapping handles real naming differences. |

The version, default filter, field extraction and malformed input checks
each have a failure path. The status allowlist rejects Docker invocation
errors. Comments explain compatibility and test intent. No redundant
wrapper, confirmed dead path, fixed sleep or product defect was identified.
The presence of a Travis file alone cannot establish whether Travis is active.

## Reproduction on jq 1.8.2

With input `{"version":100}`, substituting `.missing` for `.version` in
the Travis command returns colored `null` and status 0. The image tag
for this check is `ci-1.8.2`.

A local image derived from that tag with `ENTRYPOINT ["/usr/local/bin/jq"]`
and `CMD ["."]` emits bytes `31 30 30 0a` for input `100`. The unchanged
smoke script exits 0 on this image despite the absence of color.
