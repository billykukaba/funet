import json
from pathlib import Path

p = Path(
    r"C:\Users\dev_prl_pro\.cursor\projects\c-Users-dev-prl-pro-funet"
    r"\agent-transcripts\686c283e-bcde-47eb-8456-c6db921ca95f"
    r"\subagents\0bfc18ea-3d70-4888-aad1-c0c7ea357e4c.jsonl"
)
out = Path(r"C:\Users\dev_prl_pro\funet\_subagent_cmds")
out.mkdir(exist_ok=True)

for i, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
    try:
        o = json.loads(line)
    except Exception:
        continue
    for j, c in enumerate(o.get("message", {}).get("content", [])):
        if c.get("type") != "tool_use":
            continue
        inp = c.get("input") or {}
        cmd = inp.get("command") or ""
        contents = inp.get("contents") or ""
        blob = cmd or contents
        if not blob:
            continue
        if "ActionGateway" in blob or "publicationsForDiscover" in blob or "heroTag" in blob:
            name = f"msg{i}_{j}_{c.get('name','')}.txt"
            (out / name).write_text(blob, encoding="utf-8")
            print("wrote", name, "len", len(blob))
