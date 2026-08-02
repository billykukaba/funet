# -*- coding: utf-8 -*-
"""Extract coherent 6-tab FUNET snapshot evidence from transcripts + Local History."""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

TRANSCRIPT = Path(
    r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet"
    r"\agent-transcripts\292a6de3-66e9-48d9-a0cc-dcecf9d1e0cb"
    r"\292a6de3-66e9-48d9-a0cc-dcecf9d1e0cb.jsonl"
)
HIST_ROOT = Path(os.environ["APPDATA"]) / "Cursor" / "User" / "History"
OUT_DIR = Path(r"C:\Users\dev_prl_pro\funet\_restore_8094")
OUT_DIR.mkdir(exist_ok=True)

TARGET_SUFFIXES = (
    "root/presentation/root_page.dart",
    "root/presentation/widgets/glass_main_navigation_bar.dart",
    "discover/presentation/discover_page.dart",
    "core/jarvis/context_engine.dart",
    "core/jarvis/jarvis_action_executor.dart",
    "features/home/presentation/home_page.dart",
)


def norm(p: str) -> str:
    return p.replace("\\", "/").lower()


def extract_writes_from_transcript() -> dict[str, tuple[int, str]]:
    """Return path_suffix -> (line_no, contents) for last Write containing Discover nav."""
    best: dict[str, tuple[int, str]] = {}
    with TRANSCRIPT.open(encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            if "Write" not in line:
                continue
            if "root_page.dart" not in line and "glass_main_navigation" not in line and "discover_page.dart" not in line and "context_engine.dart" not in line:
                # still parse jarvis_action / home later broadly
                if "jarvis_action_executor.dart" not in line and "home_page.dart" not in line:
                    continue
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue
            content = obj.get("message", {}).get("content")
            if not isinstance(content, list):
                continue
            for part in content:
                if not isinstance(part, dict) or part.get("name") != "Write":
                    continue
                inp = part.get("input") or {}
                path = str(inp.get("path") or "")
                contents = inp.get("contents")
                if not path or not isinstance(contents, str) or not contents.strip():
                    continue
                n = norm(path)
                for suf in TARGET_SUFFIXES:
                    if n.endswith(suf.lower()):
                        # Prefer versions with 6-tab markers for root
                        if suf.endswith("root_page.dart"):
                            if "DiscoverPage" not in contents:
                                continue
                        best[suf] = (i, contents)
    return best


def find_history_dirs() -> list[tuple[str, Path]]:
    hits = []
    if not HIST_ROOT.exists():
        return hits
    for d in HIST_ROOT.iterdir():
        ej = d / "entries.json"
        if not ej.exists():
            continue
        try:
            data = json.loads(ej.read_text(encoding="utf-8"))
        except Exception:
            continue
        resource = str(data.get("resource") or "")
        rn = norm(resource)
        if any(s in rn for s in ("root_page.dart", "glass_main_navigation", "discover_page.dart")):
            hits.append((resource, d))
    return hits


def best_history_snapshot(hist_dir: Path, require_substr: str | None = None) -> tuple[Path, int, int] | None:
    """Pick newest non-empty snapshot; optionally requiring substring."""
    ej = hist_dir / "entries.json"
    data = json.loads(ej.read_text(encoding="utf-8"))
    entries = list(data.get("entries") or [])
    # entries usually newest last; walk reverse
    candidates = []
    for e in reversed(entries):
        if isinstance(e, dict):
            id_ = e.get("id")
            ts = int(e.get("timestamp") or 0)
        else:
            continue
        if id_ is None:
            continue
        fp = hist_dir / str(id_)
        if not fp.exists():
            continue
        size = fp.stat().st_size
        if size < 50:
            continue
        try:
            text = fp.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        if "\x00" in text[:200] and len(text.strip("\x00 \n\r\t")) < 50:
            continue
        if require_substr and require_substr not in text:
            continue
        candidates.append((fp, ts, size, text))
    if not candidates:
        return None
    # Prefer highest timestamp among non-empty matching
    fp, ts, size, text = candidates[0]
    return fp, ts, size


def main() -> None:
    writes = extract_writes_from_transcript()
    report = []
    for suf, (line, contents) in writes.items():
        out = OUT_DIR / suf.replace("/", "__")
        out.write_text(contents, encoding="utf-8")
        report.append(f"transcript_write line={line} bytes={len(contents)} -> {out.name}")
        markers = []
        if "DiscoverPage" in contents:
            markers.append("DiscoverPage")
        if "GlassMainNavigationBar" in contents:
            markers.append("GlassNav")
        if markers:
            report.append(f"  markers: {', '.join(markers)}")

    hist_hits = find_history_dirs()
    report.append(f"history_dirs={len(hist_hits)}")
    for resource, d in hist_hits:
        req = "DiscoverPage" if "root_page" in resource else None
        best = best_history_snapshot(d, require_substr=req)
        report.append(f"HIST {resource}")
        report.append(f"  dir={d.name}")
        if best:
            fp, ts, size = best
            text = fp.read_text(encoding="utf-8", errors="replace")
            name = "hist_" + d.name + "_" + fp.name
            if "root_page" in resource:
                name = "hist_root_page_" + fp.name
            elif "glass_main" in resource:
                name = "hist_glass_nav_" + fp.name
            elif "discover_page" in resource:
                name = "hist_discover_" + fp.name
            (OUT_DIR / name).write_text(text, encoding="utf-8")
            report.append(f"  best ts={ts} size={size} file={name} Discover={'DiscoverPage' in text} Glass={'GlassMainNavigationBar' in text}")
        else:
            report.append("  no matching non-empty snapshot")

    # Search all transcripts for 8094 served
    projects = Path(r"C:\Users\dev_prl_pro\.cursor\projects")
    port_hits = []
    for p in projects.rglob("*.jsonl"):
        try:
            raw = p.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        if "8094" in raw:
            port_hits.append(str(p))
    report.append("8094_jsonl_files=" + str(len(port_hits)))
    for h in port_hits[:20]:
        report.append("  " + h)

    # Also scan terminal txt for 8094
    term = Path(r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet\terminals")
    for p in term.glob("*.txt") if term.exists() else []:
        try:
            raw = p.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        if "8094" in raw:
            report.append(f"terminal_hit {p.name}")

    (OUT_DIR / "REPORT.txt").write_text("\n".join(report), encoding="utf-8")
    print("\n".join(report))


if __name__ == "__main__":
    main()
