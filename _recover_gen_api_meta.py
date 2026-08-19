#!/usr/bin/env python3
"""Reconstruct JarvisApiClient methods from JarvisClient + transcript snippets."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts")
CLIENT = Path(r"C:\Users\dev_prl_pro\funet\lib\core\jarvis\client\jarvis_client.dart")
OUT = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript")
CURRENT = Path(r"C:\Users\dev_prl_pro\funet\lib\core\jarvis\jarvis_api_client.dart")

# Collect largest dart snippets containing sendTurnV1 from any tool payload.
snippets = []
for jsonl in ROOT.rglob("*.jsonl"):
    with jsonl.open("r", encoding="utf-8", errors="replace") as f:
        for i, line in enumerate(f, 1):
            if "sendTurnV1" not in line:
                continue
            try:
                obj = json.loads(line)
            except Exception:
                continue
            content = (obj.get("message") or {}).get("content")
            if not isinstance(content, list):
                continue
            for part in content:
                if not isinstance(part, dict):
                    continue
                inp = part.get("input") or {}
                for key in ("contents", "new_string"):
                    text = inp.get(key) or ""
                    if "sendTurnV1" in text and "Future<" in text:
                        snippets.append((len(text), f"{jsonl.name}:{i}:{key}", text))

snippets.sort(reverse=True)
print(f"snippets with sendTurnV1: {len(snippets)}")
for size, src, text in snippets[:10]:
    print(f"  {size} {src} has_creator={('creatorPublish' in text)} has_goals={('goalsUpsert' in text)} methods~={text.count('Future<')}")

if snippets:
    (OUT / "sendTurnV1_largest.txt").write_text(snippets[0][2], encoding="utf-8")
    print("saved largest to sendTurnV1_largest.txt")

# Parse JarvisClient public methods that delegate to _api
src = CLIENT.read_text(encoding="utf-8")
# Find method signatures: Future<X> name({...}) { return _api.name( or await _api.name
# Also capture blocks that call _api.method
api_methods = sorted(set(re.findall(r"_api\.([A-Za-z_][A-Za-z0-9_]*)\s*\(", src)))
print(f"api methods referenced: {len(api_methods)}")
(OUT / "api_methods.txt").write_text("\n".join(api_methods), encoding="utf-8")

# Extract each JarvisClient method body that forwards to _api — reuse signatures
# Pattern: Future<Ret> name( params ) { return _api.name( ... ); }
# or async with await _api
method_blocks = re.findall(
    r"(Future<[^>]+>\s+[a-zA-Z_][a-zA-Z0-9_]*\s*\([^;]*?\)\s*(?:async\s*)?\{[\s\S]*?\n  \})",
    src,
)
print(f"method blocks: {len(method_blocks)}")

# Build a map of method name -> full client method text for signature reuse
sig_map = {}
for m in re.finditer(
    r"  (Future<[^>]+>)\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\((.*?)\)\s*(async\s*)?\{",
    src,
    re.S,
):
    ret, name, params, is_async = m.group(1), m.group(2), m.group(3), m.group(4)
    # only keep if body calls _api.<same or related>
    start = m.end()
    # find matching close brace roughly by next method or end
    sig_map[name] = (ret, params.strip(), bool(is_async))

print(f"client methods: {len(sig_map)}")
