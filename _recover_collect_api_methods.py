#!/usr/bin/env python3
"""Collect all StrReplace/Write fragments that touch jarvis_api_client methods."""
from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts")
OUT = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript")

# Search for method implementations in any dart-looking payload
method_impls: dict[str, str] = {}
for jsonl in ROOT.rglob("*.jsonl"):
    with jsonl.open("r", encoding="utf-8", errors="replace") as f:
        for i, line in enumerate(f, 1):
            if "jarvis_api_client" not in line and "Future<" not in line:
                continue
            if "creatorPublishAssist" not in line and "goalsUpsert" not in line and "sendVoiceUtterance" not in line:
                # still allow broad scan for Future methods with /v1/jarvis
                if "/v1/jarvis" not in line:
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
                    if "Future<" not in text:
                        continue
                    # extract methods
                    for m in re.finditer(
                        r"  Future<[^>]+>\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\([^)]*\)\s*(?:async\s*)?\{[\s\S]*?\n  \}",
                        text,
                    ):
                        name = m.group(1)
                        body = m.group(0)
                        if name not in method_impls or len(body) > len(method_impls[name]):
                            method_impls[name] = body

print(f"recovered method impls: {len(method_impls)}")
for name in sorted(method_impls):
    print(f"  {name} ({len(method_impls[name])} chars)")
(OUT / "recovered_api_methods.dart").write_text(
    "\n\n".join(method_impls[n] for n in sorted(method_impls)),
    encoding="utf-8",
)
