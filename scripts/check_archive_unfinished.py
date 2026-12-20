"""Check the mauer01 archive games that have no result (Result "*").

Usage: python3 scripts/check_archive_unfinished.py <project root> <output csv>
Reports recorder-perspective material on the latest board of each timeline, the side to move
when the game stopped, and whether the recorder colour label holds (first-move repertoire).
"""
import re
import sys

import engine
import pandas as pd

ROOT = sys.argv[1]
VAL = {"p": 1, "n": 3, "b": 3, "r": 5, "q": 9}

df = pd.read_csv(f"{ROOT}/data/human_corpus/manifest.csv")
a = df[(df.parse_ok == True) & (df.corpus_stratum == "mauer01_archive")].copy()
a["white"] = a.white.fillna("")
a["black"] = a.black.fillna("")


def rec_side(r):
    if r.white == "" and r.black == "Opponent" or "mauer" in r.white.lower():
        return 1
    if r.black == "" and r.white == "Opponent" or "mauer" in r.black.lower():
        return -1
    return 0


a["rec"] = a.apply(rec_side, axis=1)
a = a[a.rec != 0]
a["folder"] = a.source.str.split(":", n=1).str[1].str.rsplit("/", n=1).str[0]

rows = []
for r in a.itertuples():
    try:
        g = engine.game.from_pgn(open(f"{ROOT}/data/human_corpus/{r.file}").read())
        boards = g.get_current_boards()
    except Exception:
        continue
    tips = {}
    for l, t, c, fen in boards:
        key = (t, c)
        if l not in tips or key > tips[l][0]:
            tips[l] = (key, fen)
    w = b = 0
    for _, fen in tips.values():
        for ch in re.sub(r"[^A-Za-z]", "", fen.split(":")[0]):
            v = VAL.get(ch.lower(), 0)
            if ch.isupper():
                w += v
            else:
                b += v
    present = g.get_current_present()
    rows.append(dict(game_id=r.game_id, folder=r.folder, result=r.result, rec=r.rec,
                     status=r.ftxi_status, n_turns=r.n_turns, timelines=len(tips),
                     mat_rec=(w - b) * r.rec, check=bool(g.currently_check()),
                     present=str(present)))

out = pd.DataFrame(rows)


def outcome(r):
    if r.result == "*":
        return "unfinished"
    if r.result in ("1-0", "0-1"):
        rec_won = (r.result == "1-0") == (r.rec == 1)
        kind = "mate" if r.status in ("WHITE_WINS", "BLACK_WINS") else "no-mate"
        return f"rec {'won' if rec_won else 'lost'} ({kind})"
    return "other"


out["outcome"] = out.apply(outcome, axis=1)
out.to_csv(sys.argv[2], index=False)
print(out.present.head(3).tolist())
s = out[out.outcome != "other"]
print(s.groupby("outcome").agg(n=("mat_rec", "size"), mean_mat=("mat_rec", "mean"),
                               median_mat=("mat_rec", "median"),
                               rec_ahead=("mat_rec", lambda x: (x > 0).mean()),
                               rec_behind=("mat_rec", lambda x: (x < 0).mean()),
                               in_check=("check", "mean"),
                               turns=("n_turns", "median")).round(2))
u = s[s.outcome == "unfinished"]
print("unfinished by folder:", u.folder.value_counts().head(4).to_dict())
print("unfinished mat_rec distribution:", u.mat_rec.clip(-10, 10).value_counts().sort_index().to_dict())

# Side to move when the game stopped. ftxi's present is (turn, True) when Black is to move.
# In online play the side to move is usually the one who flags or abandons, so compare the
# unfinished games with decisive games that ended without mate.
out["rec_to_move"] = [(rec == 1) != ("True" in p) for rec, p in zip(out.rec, out.present)]
print(out[out.outcome != "other"].groupby("outcome").rec_to_move.agg(["size", "mean"]).round(3))

# Is the recorder really White in the unfinished games? Compare White's first move with the
# recorder's own White repertoire and with opponents' White repertoire (finished games).
def first_move(gid):
    m = re.search(r"^1\.\s*\(0T1\)(\S+)", open(f"{ROOT}/data/human_corpus/pgn/{gid}.5dpgn").read(), re.M)
    return m.group(1) if m else None


out["w1"] = out.game_id.map(first_move)
fin = out[out.outcome.str.startswith("rec")]
groups = {"recorder White": fin[fin.rec == 1].w1, "opponent White": fin[fin.rec == -1].w1,
          "unfinished (labelled recorder White)": out[(out.outcome == "unfinished") & (out.rec == 1)].w1}
dist = pd.DataFrame({k: v.value_counts(normalize=True) for k, v in groups.items()}).fillna(0)
tv = lambda x, y: 0.5 * (dist[x] - dist[y]).abs().sum()
print("TV distance, unfinished vs recorder White: %.3f, vs opponent White: %.3f"
      % (tv("unfinished (labelled recorder White)", "recorder White"),
         tv("unfinished (labelled recorder White)", "opponent White")))
