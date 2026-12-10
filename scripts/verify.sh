#!/usr/bin/env bash
set -euo pipefail

# Phosphene DFT verification gate for category-membrane.
# Purely deductive pipeline: zero ad-hoc bash smoke checks.
if [ -d "/data/elan" ] && [ -z "${ELAN_HOME:-}" ]; then
  export ELAN_HOME="/data/elan"
fi
export PATH="$HOME/.elan/bin:/data/elan/bin:/usr/local/bin:$PATH"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "=== [Gate 1/4] Source Hygiene Check ==="
if grep -rnE '\bsorry\b' Membrane/ 2>/dev/null; then
  echo "ERROR: Raw 'sorry' detected under Membrane/!" >&2
  exit 1
fi
echo "  [PASS] Zero 'sorry' in Membrane/ verified."

echo "=== [Gate 2/4] Compile-Time Build (lake build + category-cli) ==="
lake build Membrane
lake build category-cli

echo "=== [Gate 3/4] Test Suite Execution (lake test) ==="
lake test

echo "=== [Gate 4/4] Axiom Footprint Audit (Zero sorryAx) ==="
AXIOMS_LOG="$(mktemp)"
trap 'rm -f "$AXIOMS_LOG"' EXIT
lake env lean Membrane/Verification/Axioms.lean > "$AXIOMS_LOG" 2>&1
cat "$AXIOMS_LOG"
if grep -iE 'sorryAx|ofReduceBool' "$AXIOMS_LOG"; then
  echo "ERROR: Forbidden axiom (sorryAx or Lean.ofReduceBool) detected!" >&2
  exit 1
fi
echo "  [PASS] Axiom footprint clean: zero sorryAx."
echo "=== ALL CATEGORY MEMBRANE DFT GATES PASSED ==="
