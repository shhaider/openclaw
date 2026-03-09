#!/usr/bin/env python3
import json
import os
import sys

if len(sys.argv) < 2:
    print("usage: source_status.py <source_registry.json>")
    sys.exit(2)

path = sys.argv[1]
if not os.path.exists(path):
    print(f"missing: {path}")
    sys.exit(3)

with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

sources = data.get("sources", [])
print("source_id\tstatus\tpresent\tauthenticated\tsmoke_tested")
for s in sources:
    print(f"{s.get('source_id','')}\t{s.get('current_status','')}\t{s.get('present','')}\t{s.get('authenticated','')}\t{s.get('smoke_tested','')}")
