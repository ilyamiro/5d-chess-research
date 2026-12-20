"""Same line, same binary: how often do two games agree on the first action, within and across runs?"""
import gzip, json, collections, itertools, random
from pathlib import Path
ROOT = Path(__file__).resolve().parents[3]
W = str(ROOT / "data/piece_values/W.jsonl.gz")
S = str(Path(__file__).resolve().parent) + "/"
info = [json.loads(x) for x in gzip.open(str(ROOT / "data/why/why1_positions.jsonl.gz"), "rt")]
text = [x.strip()[4:].removesuffix(" moves") for x in gzip.open(str(ROOT / "data/why/why1_lines.g.gz"), "rt")]
kind, k = {}, 0
for r in info:
    for j, nm in enumerate(r["names"]):
        if r["run"] == "W": kind[text[k]] = "base" if j == 0 else "cut"
        k += 1
def first(f):
    out = collections.defaultdict(list)
    for x in gzip.open(f, "rt"):
        r = json.loads(x)
        if r["position"] in kind and not r["reason"].startswith("protocol"):
            out[r["position"]].append((r["moves"].split(" submit")[0], r["score"] if r["new_first"] else 1 - r["score"], r["actions"]))
    return out
runs = {"W": first(W), "A": first(S + "Y1A.jsonl.gz"), "B": first(S + "Y1B.jsonl.gz")}
def agree(a, b):
    same = tot = 0
    for t in kind:
        x, y = runs[a].get(t, []), runs[b].get(t, [])
        pairs = itertools.combinations(x, 2) if a == b else itertools.product(x, y)
        for p, q in pairs:
            same += p[0] == q[0]; tot += 1
    return same / tot, tot
for a, b in [("W", "W"), ("A", "A"), ("B", "B"), ("A", "B"), ("W", "A"), ("W", "B")]:
    print(a, b, "first action the same: %.4f of %d pairs" % agree(a, b))
for r, d in runs.items():
    for c in ("base", "cut"):
        v = [g for t, gs in d.items() if kind[t] == c for g in gs]
        print(r, c, "games", len(v), "side to move scores %.4f" % (sum(g[1] for g in v) / len(v)), "mean actions %.2f" % (sum(g[2] for g in v) / len(v)))
