# -*- coding: utf-8 -*-
"""Restore FUNET to last coherent pre-corruption snapshot (6-tab / port 8094 era).

Anchor: Local History root_page 3QkA @ ts=1785533890020 (2026-07-31 22:38)
Corruption starts: empty snapshots from 1785547851395 (2026-08-01).
"""
from __future__ import annotations

import json
import os
import shutil
from datetime import datetime
from pathlib import Path
from urllib.parse import unquote

FUNET = Path(r"C:\Users\dev_prl_pro\funet")
HIST_ROOT = Path(os.environ["APPDATA"]) / "Cursor" / "User" / "History"
# First empty root_page snapshot — do not use anything at/after this.
CORRUPTION_TS = 1785547851395
# Prefer snapshots near the last known good 6-tab save.
ANCHOR_TS = 1785533890020
REPORT = FUNET / "_restore_8094" / "RESTORE_LOG.txt"
BACKUP_SUFFIX = ".pre_8094_bak"


def resource_to_path(resource: str) -> Path | None:
    if not resource.startswith("file:///"):
        return None
    raw = unquote(resource[len("file:///") :])
    # c%3A/Users/... already unquoted to c:/Users/...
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


def pick_snapshot(hist_dir: Path) -> tuple[Path, int, int] | None:
    ej = hist_dir / "entries.json"
    if not ej.exists():
        return None
    try:
        data = json.loads(ej.read_text(encoding="utf-8"))
    except Exception:
        return None
    best = None  # (score_distance, -ts, path, ts, size)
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
        # skip NUL-corrupted
        if raw.count(0) > max(8, len(raw) // 10):
            continue
        # Prefer closest to ANCHOR_TS but not after corruption; among ties prefer newer
        distance = abs(ts - ANCHOR_TS)
        key = (distance, -ts)
        if best is None or key < best[0:2]:
            best = (distance, -ts, fp, ts, size)
    if best is None:
        return None
    return best[2], best[3], best[4]


def main() -> None:
    restored = []
    skipped_same = []
    skipped_missing = []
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
        resource = str(data.get("resource") or "")
        target = resource_to_path(resource)
        if target is None:
            continue
        picked = pick_snapshot(hist_dir)
        if picked is None:
            skipped_missing.append(str(target.relative_to(FUNET)))
            continue
        src, ts, size = picked
        try:
            content = src.read_bytes()
        except Exception as ex:
            errors.append(f"read {src}: {ex}")
            continue

        # Ensure parent exists
        target.parent.mkdir(parents=True, exist_ok=True)

        if target.exists():
            current = target.read_bytes()
            if current == content:
                skipped_same.append(str(target.relative_to(FUNET)))
                continue
            bak = Path(str(target) + BACKUP_SUFFIX)
            if not bak.exists():
                shutil.copy2(target, bak)
        target.write_bytes(content)
        dt = datetime.fromtimestamp(ts / 1000).isoformat(timespec="seconds")
        restored.append(
            f"{target.relative_to(FUNET)} <- hist/{hist_dir.name}/{src.name} ts={dt} size={size}"
        )

    lines = [
        f"anchor_ts={ANCHOR_TS}",
        f"corruption_ts={CORRUPTION_TS}",
        f"restored_count={len(restored)}",
        f"skipped_same={len(skipped_same)}",
        f"skipped_no_snapshot={len(skipped_missing)}",
        f"errors={len(errors)}",
        "",
        "=== RESTORED ===",
        *restored,
        "",
        "=== ERRORS ===",
        *errors,
    ]
    REPORT.parent.mkdir(exist_ok=True)
    REPORT.write_text("\n".join(lines), encoding="utf-8")
    print(f"restored={len(restored)} same={len(skipped_same)} missing={len(skipped_missing)} errors={len(errors)}")
    print(f"log={REPORT}")


if __name__ == "__main__":
    main()
