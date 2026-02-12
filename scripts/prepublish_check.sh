#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "Checking for sensitive patterns..."
PATTERN='(/Users/|/home/|API_KEY|SECRET|TOKEN|PASSWORD|PRIVATE KEY|BEGIN RSA|BEGIN EC|BEGIN OPENSSH)'
if rg -n --hidden -g '!/.git' -g '!/.build' -g '!/dist' -g '!scripts/prepublish_check.sh' -e "$PATTERN" .; then
  echo "Sensitive-looking content found. Please review the lines above."
  exit 1
fi

echo "Checking for non-English (CJK) characters..."
if rg -n -P --hidden -g '!/.git' -g '!/.build' -g '!/dist' -g '!scripts/prepublish_check.sh' '[\p{Han}]' .; then
  echo "Non-English text found. Please review the lines above."
  exit 1
fi

echo "Pre-publish checks passed."
