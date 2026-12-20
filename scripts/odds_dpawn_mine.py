#!/usr/bin/env python3
"""Pieces, captures, travel and mates by cell: odds_dpawn_mine.py <games.jsonl.gz> <cells, e.g. none,Pd,Pf>."""
import gzip,json,sys,collections,statistics as st
sys.path.insert(0, __import__('os').path.dirname(__file__))
from odds_main import CELLS
from replay5d import replay
V={'P':1,'N':3,'B':3,'R':5,'Q':9,'K':0}
path=sys.argv[1]; want=set(sys.argv[2].split(','))
agg=collections.defaultdict(lambda: collections.defaultdict(list))
for line in gzip.open(path,'rt'):
    r=json.loads(line)
    if r['reason'].startswith(('protocol','illegal','nobestmove')): continue
    p,s=CELLS[r['position']]
    if p not in want: continue
    white=r['score'] if r['new_first'] else 1-r['score']
    acts=list(replay(r['position'],r['moves']))[4:]  # engine actions only
    sides=['w','b'] if p=='none' else [s]
    for me in sides:
        A=agg[p,me]; sc=white if me=='w' else 1-white
        A['score'].append(sc); A['len'].append(len(acts))
        mine=[a for a in acts if a[0]==me]; theirs=[a for a in acts if a[0]!=me]
        fq=next((i for i,(_,mv) in enumerate(mine) if any(m and m['piece']=='Q' for m in mv)),99)
        A['Q in first 4'].append(fq<4)
        ftrav=next((i for i,(sd,mv) in enumerate(acts) if any(m and m['travel']!='none' for m in mv)),99)
        A['first travel is mine'].append(ftrav<99 and acts[ftrav][0]==me)
        tp=[m['piece'] for (sd,mv) in acts[ftrav:ftrav+1] for m in mv if m and m['travel']!='none']
        A['first travel piece mine Q'].append(ftrav<99 and acts[ftrav][0]==me and 'Q' in tp)
        # material won in first 10 and 20 actions (captures by me minus by them)
        for N in (10,20):
            gain=sum(V[m['captured']] for (sd,mv) in acts[:N] if sd==me for m in mv if m and m['captured'])
            loss=sum(V[m['captured']] for (sd,mv) in acts[:N] if sd!=me for m in mv if m and m['captured'])
            A[f'net capture first {N}'].append(gain-loss)
        A['my Q captures'].append(sum(1 for (sd,mv) in mine for m in mv if m and m['piece']=='Q' and m['captured']))
        A['my Q captured'].append(any(m and m['captured']=='Q' for (sd,mv) in theirs for m in mv))
        # final action of a winner
        if sc==1 and acts and acts[-1][0]==me:
            A['mate by'].append('+'.join(sorted({m['piece'] for m in acts[-1][1] if m})))
            A['mate travel'].append(any(m and m['travel']!='none' for m in acts[-1][1]))
        if sc==0 and acts and acts[-1][0]!=me:
            A['mated by'].append('+'.join(sorted({m['piece'] for m in acts[-1][1] if m})))
        A['timelines'].append(len({m['dst'][0] for (sd,mv) in acts for m in mv if m}))
for k in sorted(agg):
    A=agg[k]
    out=[f"{k} n {len(A['score'])} score {st.mean(A['score']):.3f} len {st.mean(A['len']):.1f}"]
    for f in ('Q in first 4','first travel is mine','first travel piece mine Q','my Q captured'):
        out.append(f"{f} {st.mean(A[f]):.2f}")
    for f in ('net capture first 10','net capture first 20','my Q captures','timelines'):
        out.append(f"{f} {st.mean(A[f]):+.2f}")
    print(' | '.join(out))
    for f in ('mate by','mated by'):
        c=collections.Counter(A[f]); n=sum(c.values())
        print(f"    {f} ({n}):", ', '.join(f"{a} {b/n:.0%}" for a,b in c.most_common(5)), f"| travel in mating action {st.mean(A['mate travel']):.2f}" if f=='mate by' else '')
