#!/usr/bin/env python3
"""Run S2's timeouts (Section 19): score every game left out for a timeout as a loss for the side that
timed out, or as a draw, and repeat the main tests and the comparison with run S.

  odds_swap_timeouts.py <S.jsonl.gz> <S2.jsonl.gz>
"""
import gzip
import json
import sys
import tempfile
from pathlib import Path

from odds_swap import compare, report

s, s2 = sys.argv[1:3]
with tempfile.TemporaryDirectory() as d:
    for how in ("loss", "draw"):
        out = Path(d) / f"S2_{how}.jsonl.gz"
        with gzip.open(out, "wt") as f:
            for line in gzip.open(s2, "rt"):
                r = json.loads(line)
                if r["reason"].startswith("protocol: ") and "timed out" in r["reason"]:
                    new = "NEW timed" in r["reason"]
                    r["score"] = 0.5 if how == "draw" else (0.0 if new else 1.0)
                    r["reason"] = f"timeout {how}"
                f.write(json.dumps(r) + "\n")
        print(f"== each timeout counted as a {how}")
        report([str(out)])
        compare([s], [str(out)])
