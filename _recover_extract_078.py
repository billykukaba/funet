#!/usr/bin/env python3
"""Extract the largest jarvis_api_client Write/StrReplace from 078ef51f transcript."""
from __future__ import annotations

import json
from pathlib import Path

p = Path(
    r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts"
    r"\078ef51f-4563-4ea5-9e6c-bfeab4f7ccb3\078ef51f-4563-4ea5-9e6c-bfeab4f7ccb3.jsonl"
)
OUT = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript")

best = None
all_hits = []
with p.open("r", encoding="utf-8", errors="replace") as f:
    for i, line in enumerate(f, 1):
        if "jarvis_api_client" not in line:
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
            name = part.get("name")
            inp = part.get("input") or {}
            path = str(inp.get("path") or "")
            if "jarvis_api_client.dart" not in path.replace("\\", "/"):
                continue
            for key in ("contents", "new_string"):
                text = inp.get(key) or ""
                if not text:
                    continue
                all_hits.append((len(text), i, name, key, "class JarvisApiClient" in text, "pingPath" in text, text.count("Future<")))
                if best is None or len(text) > best[0]:
                    best = (len(text), i, name, key, text)

print("hits:")
for h in sorted(all_hits, reverse=True)[:20]:
    print(f"  size={h[0]} line={h[1]} tool={h[2]} key={h[3]} hasClass={h[4]} pingPath={h[5]} futures={h[6]}")

if best:
    out = OUT / "jarvis_api_client_FROM_078.dart"
    out.write_text(best[4], encoding="utf-8")
    print(f"SAVED best size={best[0]} line={best[1]} tool={best[2]} -> {out}")
    # Also check recovered methods file size
    recovered = OUT / "recovered_api_methods.dart"
    print(f"recovered_api_methods size={recovered.stat().st_size if recovered.exists() else 0}")
