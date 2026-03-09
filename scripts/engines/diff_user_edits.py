#!/usr/bin/env python3
import argparse
import difflib
from pathlib import Path

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--original", required=True)
    ap.add_argument("--edited", required=True)
    ap.add_argument("--out", required=True)
    args = ap.parse_args()

    original = Path(args.original).read_text(encoding="utf-8")
    edited = Path(args.edited).read_text(encoding="utf-8")

    diff = list(difflib.unified_diff(
        original.splitlines(keepends=True),
        edited.splitlines(keepends=True),
        fromfile="original_draft.md",
        tofile="user_edit.md",
    ))

    added = [l[1:].strip() for l in diff if l.startswith("+") and not l.startswith("+++")]
    removed = [l[1:].strip() for l in diff if l.startswith("-") and not l.startswith("---")]

    heuristics = []
    if len(added) > len(removed):
        heuristics.append("User tends to expand detail and specificity.")
    if any("?" in a for a in added):
        heuristics.append("User may prefer rhetorical/question-driven transitions.")
    if any(len(a.split()) < 6 for a in added if a):
        heuristics.append("User often inserts concise emphasis lines.")

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(
        "# Edit Diff Learnings\n\n"
        "## Unified Diff\n\n```diff\n" + "".join(diff) + "\n```\n\n"
        "## Reusable Learnings\n" + "\n".join(f"- {h}" for h in heuristics if h) + "\n",
        encoding="utf-8",
    )

if __name__ == "__main__":
    main()
