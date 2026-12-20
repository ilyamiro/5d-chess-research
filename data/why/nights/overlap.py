"""Identical lines played in two runs: does the side-to-move score differ more than chance?"""
import gzip, json, collections, math, sys
from pathlib import Path
D = str(Path(__file__).resolve().parents[3] / "data") + "/"
def load(f):
    out = collections.defaultdict(list)
    for x in gzip.open(f, "rt"):
        r = json.loads(x)
        if not r["reason"].startswith("protocol"):
            out[r["position"]].append(r["score"] if r["new_first"] else 1 - r["score"])
    return out
runs = {"M": load(D + "odds_more/M.jsonl.gz"), "W": load(D + "piece_values/W.jsonl.gz")}
for n in (1, 2, 3, 4):
    runs[f"Y{n}"] = load(D + f"why/Y{n}.jsonl.gz")
def compare(a, b, keep=None):
    common = [t for t in runs[a] if t in runs[b] and (keep is None or keep(t))]
    if not common: return
    d = [sum(runs[a][t]) / len(runs[a][t]) - sum(runs[b][t]) / len(runs[b][t]) for t in common]
    m = sum(d) / len(d); sd = math.sqrt(sum((x - m) ** 2 for x in d) / (len(d) - 1))
    # chance: from the game counts, assuming each game is a coin with the line's pooled score
    ch = []
    for t in common:
        A, B = runs[a][t], runs[b][t]; p = (sum(A) + sum(B)) / (len(A) + len(B))
        ch.append(p * (1 - p) * (1 / len(A) + 1 / len(B)))
    print(f"{a} vs {b}: {len(common)} lines, mean diff {m:+.4f} (se {sd / math.sqrt(len(d)):.4f}, z {m / (sd / math.sqrt(len(d))):+.2f}), "
          f"var of diffs {sd * sd:.4f} vs coin-flip chance {sum(ch) / len(ch):.4f} (ratio {sd * sd / (sum(ch) / len(ch)):.2f})")
for a, b in [("W", "Y1"), ("M", "Y1"), ("W", "Y2"), ("W", "Y3"), ("W", "Y4"), ("M", "Y2"), ("M", "Y3"), ("M", "Y4"), ("Y2", "Y1"), ("Y3", "Y4")]:
    compare(a, b)
