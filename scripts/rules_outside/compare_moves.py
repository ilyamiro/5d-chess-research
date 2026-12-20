"""Compares Kairos's move lists (ktools rules dump) with 5d-chess-js's, position by position."""
import collections, re, sys
rules, jsf = sys.argv[1], sys.argv[2]
def parse_fen(fen):
    sq = {}
    for r, row in enumerate(fen.split("/")):
        x = 0
        for t in re.findall(r"[A-Za-z]\*?|\d+", row):
            if t[0].isdigit(): x += int(t)
            else: sq[x, 7 - r] = t[0]; x += 1
    return sq
pos = []
for line in open(rules):
    if line.startswith("G "): pos.append({"boards": {}, "k": set(), "player": None})
    elif line.startswith("I "): pos[-1]["player"] = int(line.split()[2])
    elif line.startswith("B "):
        _, l, t, c, fen = line.split()
        pos[-1]["boards"][int(l), int(t), int(c)] = parse_fen(fen)
    elif line.startswith("m "): pos[-1]["k"].add(line.split()[1])
js = {}
for line in open(jsf):
    if line.startswith("P "):
        p = line.split(); js[int(p[1])] = set(p[2:])
diff = collections.Counter(); ex = collections.defaultdict(list); npos = 0
for i, P in enumerate(pos):
    if i not in js: continue
    k, j = P["k"], js[i]
    if k != j: npos += 1
    for side, s in (("kairos only", k - j), ("js only", j - k)):
        for m in s:
            a, b = m.split(">"); l, t, x, y = map(int, a.split(",")); l2, t2, x2, y2 = map(int, b.split(","))
            pc = P["boards"].get((l, t, P["player"]), {}).get((x, y), "?").upper()
            kind = "same board" if (l, t) == (l2, t2) else ("straight back" if (l2 == l and (x, y) == (x2, y2)) else "other board")
            diff[side, pc, kind] += 1
            if len(ex[side, pc, kind]) < 3: ex[side, pc, kind].append((i, m))
print("positions compared", len(js), "with any difference", npos)
print("moves: kairos", sum(len(p["k"]) for i, p in enumerate(pos) if i in js), "js", sum(len(v) for v in js.values()))
for key, n in sorted(diff.items(), key=lambda z: -z[1]): print(n, key, ex[key])
