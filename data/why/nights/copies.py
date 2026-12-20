"""Split Y1's games into copy A (first half of the book) and copy B, by rebuilding sprt's order."""
import gzip, json, glob, os, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
M64 = (1 << 64) - 1
book = [x.rstrip("\n") for x in gzip.open(ROOT / "data/why/why1.g.gz", "rt")]
lines = 38812; n = 52; half = lines // 2
book = book[:lines]
out = {c: gzip.open(HERE / f"Y1{c}.jsonl.gz", "wt") for c in "AB"}
bad = 0
shard_dir = os.environ.get("SHARD_DIR", ".")
for f in glob.glob(f"{shard_dir}/Y1/odds-*/odds_*.jsonl*"):
    i = int(re.search(r"odds_(\d+)", f).group(1))
    part = [nr for nr in range(1, lines + 1) if nr % n == i]
    order = list(range(len(part)))
    st = ((i + 1) * 0x9E3779B97F4A7C15 & M64) | 1
    for j in range(len(order) - 1, 0, -1):
        st ^= (st << 13) & M64; st ^= st >> 7; st ^= (st << 17) & M64
        k = st % (j + 1); order[j], order[k] = order[k], order[j]
    with (gzip.open if f.endswith(".gz") else open)(f, "rt") as h:
        for x in h:
            r = json.loads(x)
            nr = part[order[r["pair"] % len(part)]]
            if book[nr - 1][4:].removesuffix(" moves") != r["position"]:
                bad += 1; continue
            out["A" if nr <= half else "B"].write(x)
for h in out.values(): h.close()
print("mismatches", bad)
