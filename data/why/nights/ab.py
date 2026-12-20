import sys, collections
from pathlib import Path
R = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(R / "scripts"))
import why_runs as wr
from odds_more import logit, combo, show, pval
S = Path(__file__).resolve().parent
cells = collections.defaultdict(list)
for c in "AB":
    info, y = wr.scores(R / "data/why", "why1", S / f"Y1{c}.jsonl.gz", False)
    wr.book_cells(cells, c, info, y, lambda r: r["run"])
wr.run_m(cells, info); wr.run_w(cells, info)
L, I, _ = logit(cells)
def mean(t, k):
    w = collections.Counter()
    for x in "RNB":
        w[(t, k, x), "base"] += 1/3; w[(t, k, x), "cut"] -= 1/3
    return w
def minus(a, b):
    w = collections.Counter(a); w.subtract(b); return w
for t, k in [("A","M"),("B","M"),("run","M"),("A","W"),("B","W"),("run","W")]:
    print(t, k, show(*combo(L, I, mean(t, k))))
for lab, w in [("M: A - B", minus(mean("A","M"), mean("B","M"))), ("W: A - B", minus(mean("A","W"), mean("B","W"))),
               ("gap W-M: A - B", minus(minus(mean("A","W"), mean("A","M")), minus(mean("B","W"), mean("B","M")))),
               ("M: A - run", minus(mean("A","M"), mean("run","M"))), ("M: B - run", minus(mean("B","M"), mean("run","M"))),
               ("W: A - run", minus(mean("A","W"), mean("run","W"))), ("W: B - run", minus(mean("B","W"), mean("run","W")))]:
    e, se = combo(L, I, w); print(f"{lab}: {show(e, se)}, z {e/se:+.2f}")
