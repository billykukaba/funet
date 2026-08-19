#!/usr/bin/env python3
"""Extract jarvis_api_client from transcript 292a6de3."""
from __future__ import annotations

import json
from pathlib import Path

p = Path(
    r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts"
) / "292a6de3-66e9-48d9-a0cc-dcecf9d1e0cb" / "292a6de3-66e9-48d9-a0cc-dcecf9d1e0cb.jsonl"

# Also search all for large writes containing pingPath
ROOT = p.parent.parent
OUT = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript")

best = None
for jsonl in ROOT.rglob("*.jsonl"):
    with jsonl.open("r", encoding="utf-8", errors="replace") as f:
        for i, line in enumerate(f, 1):
            if "pingPath" not in line:
                continue
            try:
                obj = json.loads(line)
            except Exception:
                continue
            content = (obj.get("message") or {}).get("content")
            # assistant tool writes
            if isinstance(content, list):
                for part in content:
                    if not isinstance(part, dict):
                        continue
                    name = part.get("name")
                    inp = part.get("input") or {}
                    # Write tool
                    if name == "Write":
                        path = str(inp.get("path") or "")
                        contents = inp.get("contents") or ""
                        if "pingPath" in contents and len(contents) > 5000:
                            print(f"WRITE {jsonl.name}:{i} path={path[-60:]} size={len(contents)}")
                            if best is None or len(contents) > best[0]:
                                best = (len(contents), contents, f"{jsonl.name}:{i}")
                    # StrReplace with large new_string
                    if name == "StrReplace":
                        ns = inp.get("new_string") or ""
                        path = str(inp.get("path") or "")
                        if "pingPath" in ns and "jarvis_api" in path.replace("\\", "/"):
                            print(f"STRREPLACE {jsonl.name}:{i} path={path[-60:]} size={len(ns)}")
            # Also check user text that might paste entire file
            text = ""
            if isinstance(content, list):
                for part in content:
                    if isinstance(part, dict) and part.get("type") == "text":
                        text += part.get("text") or ""
            elif isinstance(content, str):
                text = content
            if "class JarvisApiClient" in text and "pingPath" in text and len(text) > 8000:
                print(f"TEXT {jsonl.name}:{i} size={len(text)}")

if best:
    out = OUT / "jarvis_api_client_FULL.dart"
    out.write_text(best[1], encoding="utf-8")
    print(f"SAVED {out} size={best[0]} from {best[2]}")
else:
    print("No full Write found; dumping line 1968 context from 292a6...")
    if p.exists():
        with p.open(encoding="utf-8", errors="replace") as f:
            for i, line in enumerate(f, 1):
                if i in (1967, 1968):
                    obj = json.loads(line)
                    msg = obj.get("message") or {}
                    content = msg.get("content")
                    print("role", obj.get("role"), "type", type(content))
                    if isinstance(content, list):
                        for part in content:
                            if isinstance(part, dict):
                                print(" part", part.get("type"), part.get("name"), list((part.get("input") or {}).keys())[:10])
                                inp = part.get("input") or {}
                                if "contents" in inp:
                                    c = inp["contents"]
                                    print("  contents len", len(c), "pingPath", "pingPath" in c)
                                    (OUT / f"dump_{i}.dart").write_text(c, encoding="utf-8")
                                if "new_string" in inp:
                                    c = inp["new_string"]
                                    print("  new_string len", len(c))
                                    (OUT / f"dump_{i}_ns.txt").write_text(c[:2000], encoding="utf-8")
                    elif isinstance(content, str):
                        print("str len", len(content))
                        (OUT / f"dump_{i}_str.txt").write_text(content[:5000], encoding="utf-8")
