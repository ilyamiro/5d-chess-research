"""Y1: games of the same line in the same pair (same processes, back to back) against games in the other copy."""
import gzip, json, collections
from pathlib import Path
S = str(Path(__file__).resolve().parent) + "/"
g = {}
for c in "AB":
    d = collections.defaultdict(list)
    for x in gzip.open(S + f"Y1{c}.jsonl.gz", "rt"):
        r = json.loads(x)
        if not r["reason"].startswith("protocol"):
            d[r["position"]].append((r["score"] if r["new_first"] else 1 - r["score"], r["moves"], r["new_first"]))
    g[c] = d
same_res = [0, 0]; cross_res = [0, 0]; same_game = [0, 0]; cross_game = [0, 0]
for t in g["A"]:
    a, b = g["A"].get(t, []), g["B"].get(t, [])
    if len(a) == 2 and len(b) == 2:
        for x, y in ((a[0], a[1]), (b[0], b[1])):
            same_res[0] += x[0] == y[0]; same_res[1] += 1
            same_game[0] += x[1] == y[1]; same_game[1] += 1
        for x in a:
            for y in b:
                cross_res[0] += x[0] == y[0]; cross_res[1] += 1
                cross_game[0] += x[1] == y[1]; cross_game[1] += 1
print("same result: within pair %.4f, across copies %.4f" % (same_res[0] / same_res[1], cross_res[0] / cross_res[1]))
print("identical game: within pair %.4f, across copies %.4f" % (same_game[0] / same_game[1], cross_game[0] / cross_game[1]))
