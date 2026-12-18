
#!/usr/bin/env bash

set -euo pipefail

IMAGE="${1:-url-shortener:e2e}"
DATA_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$DATA_DIR"
}

trap cleanup EXIT

echo "Running console E2E scenario..."

OUTPUT=$(printf '1\n0\n' | docker run --rm -i \
  -v "$DATA_DIR:/app/data" \
  "$IMAGE" 2>&1)

echo "$OUTPUT"

echo "$OUTPUT" | grep -Eq 'UUID: [0-9a-fA-F-]{36}' || {
  echo "ERROR: User UUID was not printed"
  exit 1
}

test -f "$DATA_DIR/storage.json" || {
  echo "ERROR: storage.json was not created"
  exit 1
}

UUID=$(echo "$OUTPUT" | grep -Eo '[0-9a-fA-F-]{36}' | head -n 1)

grep -q "$UUID" "$DATA_DIR/storage.json" || {
  echo "ERROR: Created user UUID not found in storage.json"
  exit 1
}

echo "E2E PASSED: user created and persisted successfully."
