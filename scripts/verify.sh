#!/usr/bin/env bash
set -euo pipefail

# Phosphene DFT verification gate for category-membrane.
# Executes the pure Lean 4 test runner (`lake test` -> `Membrane.Test.Main`).
if [ -d "/data/elan" ] && [ -z "${ELAN_HOME:-}" ]; then
  export ELAN_HOME="/data/elan"
fi
export PATH="$HOME/.elan/bin:/data/elan/bin:/usr/local/bin:$PATH"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

lake build Membrane
lake build category-cli
lake test
