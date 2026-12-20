#!/usr/bin/env python3
"""How Kairos rates the start of each cell, by colour: odds_dpawn_belief.py <games.jsonl.gz> (run from scripts/)."""
import gzip,json,sys,collections,statistics as st
sys.path.insert(0,'scripts')
from odds_main import CELLS
path=sys.argv[1]
G=collections.defaultdict(list)
for line in gzip.open(path,'rt'):
    r=json.loads(line)
    if r['reason'].startswith(('protocol','illegal','nobestmove')): continue
    p,s=CELLS[r['position']]
    white=r['score'] if r['new_first'] else 1-r['score']
    ev=[e if e is not None else 0 for e in r["evals"]]
    # eval in White's view per action: even index white to move
    wv=[e if i%2==0 else -e for i,e in enumerate(ev)]
    if p=='none':
        for side in 'wb': G['none',side].append((white if side=='w' else 1-white, wv if side=='w' else [-x for x in wv], r['actions'], side))
    else:
        G[p,s].append((white if s=='w' else 1-white, wv if s=='w' else [-x for x in wv], r['actions'], s))
def clip(x): return max(-2000,min(2000,x))
print("cell side n score | eval(view of side w/o piece; control: that colour) at its own first action, at opponent's first action, med at action 10, 20 | mean length")
for k in sorted(G):
    rows=G[k]
    sc=st.mean(r[0] for r in rows)
    side=k[1]
    own0 = 0 if side=='w' else 1
    def at(i): 
        v=[clip(r[1][i]) for r in rows if len(r[1])>i]
        return st.median(v), st.mean(v)
    a=at(own0); b=at(1-own0); c=at(10); d=at(20)
    print(k, len(rows), f"{sc:.3f}", f"own0 med {a[0]:.0f} mean {a[1]:.0f} | opp0 med {b[0]:.0f} mean {b[1]:.0f} | a10 {c[0]:.0f} | a20 {d[0]:.0f} | len {st.mean(r[2] for r in rows):.1f}")
