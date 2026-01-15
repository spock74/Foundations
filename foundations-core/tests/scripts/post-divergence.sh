#!/usr/bin/env zsh

# Default values: Two slightly different texts
TEXT_P="${1:-BANANA}"
TEXT_Q="${2:-BACANA}"
URL="http://127.0.0.1:8080/api/science/divergence"

echo "Testing KL-Divergence API..."
echo "Payload: Text_P='$TEXT_P', Text_Q='$TEXT_Q'"
echo "Target: $URL"
echo "----------------------------------------"

# Construct JSON payload properly
JSON_PAYLOAD=$(printf '{"text_p": "%s", "text_q": "%s"}' "$TEXT_P" "$TEXT_Q")

curl -v "$URL" \
     -H "Content-Type: application/json" \
     -d "$JSON_PAYLOAD"

echo "\n----------------------------------------"
