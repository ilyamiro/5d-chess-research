"""Do shards (machines) differ more than chance? Side-to-move score per shard, pair as the unit."""
import gzip, json, os, sys, glob, re, math, statistics
from pathlib import Path
def rows(f):
    with (gzip.open if f.endswith(".gz") else open)(f, "rt") as h:
        for x in h:
            r = json.loads(x)
            e = r["reason"].split(":")[0]
            if e == "protocol": continue
            yield r
for run in sys.argv[1:]:
    shard_dir = os.environ.get("SHARD_DIR", ".")
    files = sorted(glob.glob(f"{shard_dir}/{run}/odds-*/odds_*.jsonl*"))
    means, ns, pairvar = [], [], []
    for f in files:
        pairs = {}
        for r in rows(f):
            s = r["score"] if r["new_first"] else 1 - r["score"]
            pairs.setdefault(r["pair"], []).append(s)
        v = [statistics.mean(p) for p in pairs.values()]
        means.append(statistics.mean(v)); ns.append(len(v)); pairvar.append(statistics.pvariance(v))
    grand = sum(m * n for m, n in zip(means, ns)) / sum(ns)
    w = statistics.mean(pairvar)
    chi = sum((m - grand) ** 2 / (w / n) for m, n in zip(means, ns))
    df = len(means) - 1
    z = (chi - df) / math.sqrt(2 * df)
    sd = statistics.pstdev(means); exp = math.sqrt(w / statistics.mean(ns))
    print(f"{run}: {len(means)} shards, mean {grand:.3f}, sd of shard means {sd:.4f} vs chance {exp:.4f}, chi2 {chi:.0f} on {df} (z {z:+.1f}), min {min(means):.3f} max {max(means):.3f}")
