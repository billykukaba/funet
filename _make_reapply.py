from pathlib import Path

raw = Path("_subagent_cmds/msg14_1_Shell.txt").read_text(encoding="utf-8")
idx = raw.find("from pathlib")
script = raw[idx:]
# Drop trailing PowerShell after the Python script ends.
# Script ends with: print('edited:', edited)
marker = "print('edited:', edited)"
end = script.find(marker)
if end >= 0:
    script = script[: end + len(marker)] + "\n"
else:
    # fallback: cut at '@
    at = script.find("\n'@")
    if at >= 0:
        script = script[:at] + "\n"

Path("_reapply_compile_fix.py").write_text(script, encoding="utf-8")
print("lines", script.count("\n") + 1)
print("tail:", repr(script[-120:]))
