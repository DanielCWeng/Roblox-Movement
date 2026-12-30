#!/usr/bin/env python3
"""Rebuilds lib/api.json (methods, events and callbacks of every engine class) from luau-lsp's globalTypes.d.luau.
Usage: python3 tools/viewer/lib/gen_api.py path/to/globalTypes.d.luau"""
import json, re, sys, pathlib

classes, current = {}, None
for line in open(sys.argv[1], encoding="utf-8"):
    m = re.match(r"declare (?:extern type|class) (\w+)(?: extends (\w+))?", line)
    if m:
        current = classes.setdefault(m[1], {"methods": {}, "events": [], "props": {}})
        continue
    if line.startswith("end"):
        current = None
    if current is None:
        continue
    m = re.match(r"\s+function (\w+)\(self.*?\)\s*:\s*(.+)$", line)
    if m:
        current["methods"][m[1]] = m[2].strip()
        continue
    m = re.match(r"\s+(\w+): (.+)$", line)
    if m:
        if m[2].startswith("RBXScriptSignal"):
            current["events"].append(m[1])
        else:
            current["props"][m[1]] = m[2].strip()
known = {k: v for k, v in classes.items() if v["methods"] or v["events"] or v["props"]}
pathlib.Path(__file__).with_name("api.json").write_text(json.dumps(known, separators=(",", ":"), sort_keys=True))
print(len(known), "classes")
