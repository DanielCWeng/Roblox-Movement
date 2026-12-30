#!/usr/bin/env bash
# Runs every automated check: unit tests, static analysis, formatting, Rojo build.
# Usage, from anywhere in the repo:  scripts/check.sh
# The tools (lune, luau-lsp, rojo, stylua) are looked up on PATH, then in a tools/bin folder next to or above the repo.
set -euo pipefail
cd "$(dirname "$0")/.."

for up in .. ../.. ../../..; do
	if [ -d "$up/tools/bin" ]; then
		TOOLS="$(cd "$up/tools" && pwd)"
		export PATH="$PATH:$TOOLS/bin"
		break
	fi
done
TYPES="${ROBLOX_TYPES:-${TOOLS:-}/types/globalTypes.d.luau}"

echo "== Unit tests (Lune)"
lune run tests/run

echo "== Static analysis (luau-lsp)"
rojo sourcemap default.project.json --output sourcemap.json
luau-lsp analyze --definitions="$TYPES" --sourcemap=sourcemap.json --flag:LuauSolverV2=false \
	--settings=scripts/luau-lsp.json --ignore='**/Vendor/**' src

echo "== Formatting (stylua)"
stylua --check src tests --glob '**/*.luau' --glob '!**/Vendor/**'

echo "== Rojo build"
mkdir -p build
rojo build default.project.json --output build/ChessShenanigans.rbxl
echo "All checks passed."
