#!/usr/bin/env bash
# Compiles the renderer into tools/viewer/.build when a source file is newer than the program.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
out="$here/../.build"
mkdir -p "$out"
if [[ -x "$out/render" && -s "$out/fonts.json" ]] && [[ -z "$(find "$here" "$here/../fonts" -newer "$out/fonts.json" -type f -print -quit)" ]]; then
	exit 0
fi
echo "viewer: compiling the renderer (once, about a minute)" >&2
flags=(-O3 -ffast-math -fno-finite-math-only -mcpu=native -std=c++17 -pthread -Wall -Wextra -Wno-misleading-indentation -Wno-unused-function -Wno-psabi)
[[ "$(uname -m)" == x86_64 ]] && flags=("${flags[@]/-mcpu=native/-march=native}")
objects=()
for source in main scene materials trace post gui; do
	nice -n 19 g++ "${flags[@]}" -c "$here/$source.cpp" -o "$out/$source.o"
	objects+=("$out/$source.o")
done
g++ -pthread "${objects[@]}" -o "$out/render"
"$out/render" --fonts "$here/../fonts" --metrics "$out/fonts.json"
