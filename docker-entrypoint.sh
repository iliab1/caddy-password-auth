#!/bin/sh
set -euo pipefail

# Check required environment variables
if [ -z "${ORIGIN:-}" ]; then
    echo "ERROR: ORIGIN env var is required"
    exit 1
fi

# Set PORT default
export PORT="${PORT:-80}"

# Handle Basic Authentication
BASIC_AUTH_BLOCK=""
if [ -n "${BASIC_AUTH:-}" ]; then
    USERNAME="${BASIC_AUTH%%:*}"
    PASSWORD="${BASIC_AUTH#*:}"
    
    TEMP_HTPASSWD="/tmp/.htpasswd"
    htpasswd -b -B -c "$TEMP_HTPASSWD" "$USERNAME" "$PASSWORD" >/dev/null 2>&1
    HASH=$(cut -d: -f2 < "$TEMP_HTPASSWD")
    rm -f "$TEMP_HTPASSWD"
    
    BASIC_AUTH_BLOCK="basic_auth {
    $USERNAME $HASH
}"
fi

export BASIC_AUTH_BLOCK

# Generate Caddyfile from template
envsubst < /etc/caddy/Caddyfile.template > /etc/caddy/Caddyfile

# Start Caddy
exec caddy run --config /etc/caddy/Caddyfile --adapter caddyfile

