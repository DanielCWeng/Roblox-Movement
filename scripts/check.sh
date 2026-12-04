#!/usr/bin/env bash
# Runs every automated check: unit tests, static analysis, Rojo build.
# Usage (from the repo root):  scripts/check.sh
# Tools are looked up on PATH, then in ../tools/bin (where the build server keeps them).
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PATH:$(cd .. && pwd)/tools/bin"
TYPES="${ROBLOX_TYPES:-$(cd .. && pwd)/tools/types/globalTypes.d.luau}"

echo "== Unit tests (Lune)"
lune run tests/run

echo "== Static analysis (luau-lsp)"
rojo sourcemap default.project.json --output sourcemap.json
luau-lsp analyze --definitions="$TYPES" --sourcemap=sourcemap.json --flag:LuauSolverV2=false \
	--settings=scripts/luau-lsp.json src

echo "== Rojo build"
mkdir -p build
rojo build default.project.json --output build/ChessShenanigans.rbxl
echo "All checks passed."
