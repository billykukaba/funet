#!/usr/bin/env python3
"""Find largest jarvis_api_client Write across transcripts."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(
    r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts"
)
OUT = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript\jarvis_api_client_BEST.dart")

best = None  # (size, path, line, contents)
count = 0
for p in ROOT.rglob("*.jsonl"):
    with p.open("r", encoding="utf-8", errors="replace") as f:
        for i, line in enumerate(f, 1):
            if "jarvis_api_client.dart" not in line or "Write" not in line:
                continue
            try:
                obj = json.loads(line)
            except Exception:
                continue
            content = (obj.get("message") or {}).get("content")
            if not isinstance(content, list):
                continue
            for part in content:
                if not isinstance(part, dict) or part.get("name") != "Write":
                    continue
                inp = part.get("input") or {}
                path = str(inp.get("path") or "")
                contents = inp.get("contents") or ""
                if "jarvis_api_client.dart" not in path.replace("\\", "/"):
                    continue
                count += 1
                size = len(contents)
                flags = {
                    "pingPath": "pingPath" in contents,
                    "sendTurnV1": "sendTurnV1" in contents,
                    "creatorPublish": "creatorPublish" in contents,
                    "goalsUpsert": "goalsUpsert" in contents,
                    "scenarioSimulation": "scenarioSimulation" in contents,
                }
                print(f"{p.name}:{i} size={size} flags={flags}")
                if best is None or size > best[0]:
                    best = (size, p, i, contents)

print(f"total_writes={count}")
if best:
    OUT.write_text(best[3], encoding="utf-8")
    print(f"BEST size={best[0]} from {best[1].name}:{best[2]} -> {OUT}")
