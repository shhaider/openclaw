#!/usr/bin/env python3
import json
import os
import subprocess
import sys
import time
from pathlib import Path

if len(sys.argv) < 3:
    print("usage: pinchtab_fetch.py <url> <output_dir>")
    sys.exit(2)

url = sys.argv[1]
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
log = out / "pinchtab.log"

status = {
    "url": url,
    "engine": "pinchtab",
    "ok": False,
    "started_server": False,
}

def run(cmd):
    return subprocess.run(cmd, text=True, capture_output=True)

server_proc = None
try:
    health = run(["pinchtab", "health"])
    if health.returncode != 0:
        lf = open(log, "a", encoding="utf-8")
        server_proc = subprocess.Popen(["pinchtab"], stdout=lf, stderr=lf)
        status["started_server"] = True
        for _ in range(20):
            time.sleep(0.5)
            h2 = run(["pinchtab", "health"])
            if h2.returncode == 0:
                break

    nav = run(["pinchtab", "nav", url])
    txt = run(["pinchtab", "text", "--raw"])
    title = run(["pinchtab", "eval", "document.title"])

    (out / "nav.out").write_text((nav.stdout or "") + (nav.stderr or ""), encoding="utf-8")
    (out / "text.out").write_text((txt.stdout or "") + (txt.stderr or ""), encoding="utf-8")
    (out / "title.out").write_text((title.stdout or "") + (title.stderr or ""), encoding="utf-8")

    ok = nav.returncode == 0 and txt.returncode == 0
    status.update({
        "ok": ok,
        "nav_rc": nav.returncode,
        "text_rc": txt.returncode,
        "title_rc": title.returncode,
        "artifacts": [str(out / "nav.out"), str(out / "text.out"), str(out / "title.out")],
    })
except Exception as e:
    status.update({"ok": False, "error": str(e)[:400]})
finally:
    if server_proc is not None:
        try:
            server_proc.terminate()
            server_proc.wait(timeout=5)
        except Exception:
            pass

(out / "status.json").write_text(json.dumps(status, ensure_ascii=False, indent=2), encoding="utf-8")
print(str(out / "status.json"))
