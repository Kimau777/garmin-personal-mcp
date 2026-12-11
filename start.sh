#!/bin/sh
set -eu

: "${GARMIN_PERSONAL_API_KEY:?Missing Garmin API key}"
: "${MCP_ACCESS_TOKEN:?Missing MCP access token}"

case "$MCP_ACCESS_TOKEN" in
    *[!a-fA-F0-9]*)
        echo "Access token must be hexadecimal"
        exit 1
        ;;
esac

if [ "${#MCP_ACCESS_TOKEN}" -lt 64 ]; then
    echo "Access token is too short"
    exit 1
fi

caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile

garmin-personal-mcp --http \
    --host 127.0.0.1 \
    --port 8491 &

GARMIN_PID=$!

trap 'kill "$GARMIN_PID" 2>/dev/null || true' EXIT
trap 'exit 0' INT TERM

caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
