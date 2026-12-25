FROM debian:trixie-slim AS download

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

ARG TARGETARCH=amd64
ARG JQ_VER=1.8.2
ARG SOURCE
ARG JQ_SHA256
COPY jq-checksums.txt /tmp/jq-checksums.txt
RUN set -eu; \
    if [ "$TARGETARCH" != amd64 ]; then \
        echo "Use --platform=linux/amd64 with the release binaries." >&2; exit 1; \
    fi; \
    case "$JQ_VER" in \
        ''|*[!0-9A-Za-z.-]*) echo "Invalid JQ_VER." >&2; exit 1 ;; \
    esac; \
    case "$JQ_VER" in \
        1.3|1.4) asset=jq-linux-x86_64 ;; \
        1.5|1.6) asset=jq-linux64 ;; \
        *) asset=jq-linux-amd64 ;; \
    esac; \
    if [ -z "${SOURCE:-}" ]; then \
        SOURCE="https://github.com/jqlang/jq/releases/download/jq-$JQ_VER/$asset"; \
        if [ -z "${JQ_SHA256:-}" ]; then \
            JQ_SHA256="$(awk -v version="$JQ_VER" '$1 == version { print $2 }' /tmp/jq-checksums.txt)"; \
        fi; \
    fi; \
    case "${JQ_SHA256:-}" in \
        ''|*[!0-9a-fA-F]*) echo "A valid JQ_SHA256 is required for this version or SOURCE." >&2; exit 1 ;; \
    esac; \
    if [ "${#JQ_SHA256}" -ne 64 ]; then \
        echo "JQ_SHA256 must contain 64 hexadecimal characters." >&2; exit 1; \
    fi; \
    curl --fail --silent --show-error --location --retry 3 \
        --connect-timeout 15 --max-time 120 --proto '=https' --proto-redir '=https' \
        --output /tmp/jq -- "$SOURCE"; \
    printf '%s  %s\n' "$JQ_SHA256" /tmp/jq | sha256sum --check --strict; \
    install -D -m 0755 /tmp/jq /usr/local/bin/jq

FROM debian:trixie-slim
COPY --from=download /usr/local/bin/jq /usr/local/bin/jq
ENTRYPOINT ["/usr/local/bin/jq", "-C"]
CMD ["."]
