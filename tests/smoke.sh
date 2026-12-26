#!/usr/bin/env bash
set -euo pipefail

image=${1:?Usage: smoke.sh IMAGE JQ_VERSION}
version=${2:?Usage: smoke.sh IMAGE JQ_VERSION}
run=(docker run --platform linux/amd64 --rm --network none --read-only
     --cap-drop ALL --security-opt no-new-privileges)

# jq 1.3 sends its version to stderr and uses a different prefix.
actual=$("${run[@]}" "$image" --version 2>&1)
if [[ $actual != "jq-$version" && $actual != "jq version $version" ]]; then
  printf 'Expected jq-%s, got %s\n' "$version" "$actual" >&2
  exit 1
fi

# Request color explicitly so a missing -C in the entrypoint fails this check.
expected=$(printf '%s\n' '100' | "${run[@]}" -i "$image" -C '.')
actual=$(printf '%s\n' '100' | "${run[@]}" -i "$image")
if [[ -z $actual || $actual != "$expected" ]]; then
  printf 'Expected the default command to apply the identity filter with color\n' >&2
  exit 1
fi

actual=$(printf '%s\n' '{"version":100}' | "${run[@]}" -i "$image" -M '.version')
if [[ $actual != 100 ]]; then
  printf 'Expected filter output 100, got %s\n' "$actual" >&2
  exit 1
fi

status=0
printf '%s\n' '{not-json}' | "${run[@]}" -i "$image" -M '.' >/dev/null 2>&1 || status=$?
# Docker reserves statuses 125–127 for invocation errors, not jq parse failures.
case "$status" in
  1|4|5) ;;
  *) printf 'Expected a jq parse error, got exit %s\n' "$status" >&2; exit 1 ;;
esac

printf 'jq-%s container smoke checks passed\n' "$version"
