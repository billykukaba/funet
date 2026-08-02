# -*- coding: utf-8 -*-
"""Re-restore FUNET: newest non-empty Local History snapshot BEFORE corruption."""
from __future__ import annotations

import json
import os
import shutil
from datetime import datetime
from pathlib import Path
from urllib.parse import unquote

FUNET = Path(r"C:\Users\dev_prl_pro\funet")
HIST_ROOT = Path(os.environ["APPDATA"]) / "Cursor" / "User" / "History"
CORRUPTION_TS = 1785547851395  # 2026-08-01 first empty root
BACKUP_SUFFIX = ".pre_8094_bak"
REPORT = FUNET / "_restore_8094" / "RESTORE_LOG_V2.txt"


def resource_to_path(resource: str) -> Path | None:
    if not resource.startswith("file:///"):
        return None
    raw = unquote(resource[len("file:///") :])
    p = Path(raw)
    try:
        p = p.resolve()
    except Exception:
        return None
    try:
        p.relative_to(FUNET.resolve())
    except ValueError:
        return None
    return p


def pick_newest_before_corruption(hist_dir: Path):
    ej = hist_dir / "entries.json"
    if not ej.exists():
        return None
    try:
        data = json.loads(ej.read_text(encoding="utf-8"))
    except Exception:
        return None
    best = None  # (ts, path, size)
    for e in data.get("entries") or []:
        if not isinstance(e, dict):
            continue
        id_ = e.get("id")
        ts = int(e.get("timestamp") or 0)
        if id_ is None or ts <= 0 or ts >= CORRUPTION_TS:
            continue
        fp = hist_dir / str(id_)
        if not fp.exists():
            continue
        size = fp.stat().st_size
        if size < 40:
            continue
        try:
            raw = fp.read_bytes()
        except Exception:
            continue
        if raw.count(0) > max(8, len(raw) // 10):
            continue
        if best is None or ts > best[0]:
            best = (ts, fp, size)
    return best


def main() -> None:
    restored = []
    same = 0
    errors = []
    for hist_dir in HIST_ROOT.iterdir():
        if not hist_dir.is_dir():
            continue
        ej = hist_dir / "entries.json"
        if not ej.exists():
            continue
        try:
            data = json.loads(ej.read_text(encoding="utf-8"))
        except Exception:
            continue
        target = resource_to_path(str(data.get("resource") or ""))
        if target is None:
            continue
        # Skip temp extract folder artifacts if they ever appeared in history
        rel = str(target.relative_to(FUNET)).replace("\\", "/")
        if rel.startswith("_restore_8094/"):
            continue
        picked = pick_newest_before_corruption(hist_dir)
        if picked is None:
            continue
        ts, src, size = picked
        content = src.read_bytes()
        target.parent.mkdir(parents=True, exist_ok=True)
        if target.exists() and target.read_bytes() == content:
            same += 1
            continue
        bak = Path(str(target) + BACKUP_SUFFIX)
        if target.exists() and not bak.exists():
            shutil.copy2(target, bak)
        target.write_bytes(content)
        dt = datetime.fromtimestamp(ts / 1000).isoformat(timespec="seconds")
        restored.append(f"{rel} <- {hist_dir.name}/{src.name} ts={dt} size={size}")

    # Remove broken extract dart files from analyze path
    extract = FUNET / "_restore_8094"
    removed = []
    if extract.exists():
        for p in extract.glob("*.dart"):
            p.unlink()
            removed.append(p.name)

    # Keep widgets mic as re-export of jarvis mic (Jul-31 jarvis version)
    mic = FUNET / "lib" / "core" / "widgets" / "jarvis_mic_button.dart"
    mic.write_text(
        "export 'package:funet/core/jarvis/jarvis_mic_button.dart';\n",
        encoding="utf-8",
    )

    lines = [
        f"restored={len(restored)}",
        f"same={same}",
        f"errors={len(errors)}",
        f"removed_extracts={removed}",
        "",
        *restored,
        *errors,
    ]
    REPORT.write_text("\n".join(lines), encoding="utf-8")
    print(f"restored={len(restored)} same={same} removed={removed}")


if __name__ == "__main__":
    main()
