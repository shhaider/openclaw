#!/usr/bin/env python3
import json
import os
import sys
from pathlib import Path

if len(sys.argv) < 3:
    print("usage: scrapling_fetch.py <url> <output_dir>")
    sys.exit(2)

url = sys.argv[1]
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)

status = {
    "url": url,
    "engine": "scrapling",
    "ok": False,
}

try:
    from scrapling import Fetcher
    try:
        Fetcher.configure(auto_match=False)
    except Exception:
        pass
    fetcher = Fetcher(auto_match=False)
    resp = fetcher.get(url)
    title = resp.css("title::text").get() if hasattr(resp, "css") else None
    h1 = resp.css("h1::text").get() if hasattr(resp, "css") else None
    p1 = resp.css("p::text").get() if hasattr(resp, "css") else None

    extracted = {
        "title": title,
        "h1": h1,
        "first_paragraph": p1,
    }
    (out / "scrapling_extract.json").write_text(json.dumps(extracted, ensure_ascii=False, indent=2), encoding="utf-8")
    status.update({
        "ok": True,
        "http_status": getattr(resp, "status", None) or getattr(resp, "status_code", None),
        "artifacts": [str(out / "scrapling_extract.json")],
    })
except Exception as e:
    status.update({"ok": False, "error": str(e)[:400]})

(out / "status.json").write_text(json.dumps(status, ensure_ascii=False, indent=2), encoding="utf-8")
print(str(out / "status.json"))
