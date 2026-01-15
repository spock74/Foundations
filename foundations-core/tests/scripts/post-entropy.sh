#!/usr/bin/env zsh

# Default values
TEXT="${1:-CARRAPATO}"
ORDER="${2:-1}"
URL="http://127.0.0.1:8080/api/science/entropy"

echo "Testing Entropy API..."
echo "Payload: Text='$TEXT', Order=$ORDER"
echo "Target: $URL"
echo "----------------------------------------"

curl -v -X POST "$URL" \
     -H "Content-Type: application/json" \
     -d "{\"text\": \"$TEXT\", \"order\": $ORDER}"

echo -e "\n----------------------------------------"
