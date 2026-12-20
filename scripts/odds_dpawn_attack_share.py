#!/usr/bin/env python3
"""Early f7/f2 time-travel captures and the score with and without them: odds_dpawn_attack_share.py <games.jsonl.gz> [actions]."""
import gzip,json,sys,collections,math
sys.path.insert(0, __import__('os').path.dirname(__file__))
from odds_main import CELLS
from replay5d import replay
FILES='abcdefgh'
path=sys.argv[1]; K=int(sys.argv[2]) if len(sys.argv)>2 else 3
D=collections.defaultdict(list)
for line in gzip.open(path,'rt'):
    r=json.loads(line)
    if r['reason'].startswith(('protocol','illegal','nobestmove')): continue
    p,s=CELLS[r['position']]
    if p not in ('none','Pd','Pf'): continue
    white=r['score'] if r['new_first'] else 1-r['score']
    rep=list(replay(r['position'],r['moves']))[4:]
    for me in (['w','b'] if p=='none' else [s]):
        target='f7' if me=='w' else 'f2'
        mine=[mv for sd,mv in rep if sd==me][:K]
        hit=any(m and m['travel']!='none' and m['captured'] and FILES[m['dst'][2]]+str(m['dst'][3]+1)==target for mv in mine for m in mv)
        D[p,me,hit].append(white if me=='w' else 1-white)
lo=lambda x: math.log(x/(1-x))*400/math.log(10)
for p in ('none','Pd','Pf'):
    for me in 'wb':
        a,b=D[p,me,True],D[p,me,False]
        n=len(a)+len(b)
        print(f"{p} {me}: time-travel capture on f7/f2 in first {K} actions in {len(a)/n:.0%} of {n}; score with it {sum(a)/max(1,len(a)):.3f}, without it {sum(b)/max(1,len(b)):.3f}, all {(sum(a)+sum(b))/n:.3f}")
