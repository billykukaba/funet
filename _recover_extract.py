#!/usr/bin/env python3
"""Extract Write tool contents for emptied dart files from agent transcripts."""
from __future__ import annotations

import json
from pathlib import Path

TARGETS = [
    "funet_live_player.dart",
    "funet_fusion_live_layout.dart",
    "funet_video_focus_binder.dart",
    "publication_caption.dart",
    "home_upcoming_card.dart",
    "funet_media_viewer_page.dart",
    "jarvis_api_client.dart",
    "funet_motion.dart",
    "funet_reaction_chrome.dart",
    "background_voice_service.dart",
]

OUT_DIR = Path(r"C:\Users\dev_prl_pro\funet\_recover_from_transcript")
ROOT = Path(
    r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\agent-transcripts"
)

# Prefer the recovery transcript first, then all others.
prefer = [
    ROOT
    / "686c283e-bcde-47eb-8456-c6db921ca95f"
    / "686c283e-bcde-47eb-8456-c6db921ca95f.jsonl"
]


def path_matches(path: str, target: str) -> bool:
    norm = path.replace("\\", "/")
    return norm.endswith("/" + target) or norm.endswith(target)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    jsonl_files: list[Path] = []
    for p in prefer:
        if p.exists():
            jsonl_files.append(p)
    for p in sorted(ROOT.rglob("*.jsonl")):
        if p not in jsonl_files:
            jsonl_files.append(p)

    latest: dict[str, tuple[str, int, str]] = {}
    hits: dict[str, int] = {t: 0 for t in TARGETS}

    for jsonl in jsonl_files:
        try:
            with jsonl.open("r", encoding="utf-8", errors="replace") as f:
                for i, line in enumerate(f, 1):
                    if "Write" not in line:
                        continue
                    if not any(t in line for t in TARGETS):
                        continue
                    try:
                        obj = json.loads(line)
                    except Exception:
                        continue
                    msg = obj.get("message") or {}
                    content = msg.get("content")
                    if not isinstance(content, list):
                        continue
                    for part in content:
                        if not isinstance(part, dict):
                            continue
                        if part.get("type") != "tool_use":
                            continue
                        if part.get("name") != "Write":
                            continue
                        inp = part.get("input") or {}
                        path = str(inp.get("path") or "")
                        contents = inp.get("contents")
                        if not contents or not path:
                            continue
                        for t in TARGETS:
                            if path_matches(path, t):
                                hits[t] += 1
                                latest[t] = (str(jsonl), i, contents)
        except Exception as e:
            print(f"ERR {jsonl}: {e}")

    for t, count in hits.items():
        print(f"{t}: {count} writes")
        if t in latest:
            src, line_no, contents = latest[t]
            out = OUT_DIR / t
            out.write_text(contents, encoding="utf-8")
            print(f"  -> saved {out} ({len(contents)} chars) from {Path(src).name}:{line_no}")
        else:
            print("  -> NOT FOUND")


if __name__ == "__main__":
    main()
