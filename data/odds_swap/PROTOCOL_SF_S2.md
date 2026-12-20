# Runs SF and S2, run S with a second engine and at ten times the search: protocol

Written 18 December 2026, after run S and before any game of these two runs was played. For SF I played 102 test games of ftxi on my computer at 200 ms per move, three openings with all 17 starting positions, and looked only at how they ended (all by checkmate), not at who won. Nothing was played for S2, which uses the program of run S unchanged. The SHA-256 of this file is in the commit messages of both runs on the `odds` branch, so a later change would show.

## Why

Run S found the Rook worth 60 Elo less than the Bishop and 49 less than the Knight in one game, but only for Kairos at 10,000 positions per move. Two questions are left. First, whether the Rook below the Knight is only Kairos's view: in ftxi's games with a missing piece the Rook and the Knight couldn't be told apart (−3 Elo, p = 0.58 at F3; +8 Elo at F2), but those come from differences between two large handicaps, and a game near 50% measures the difference much more precisely. Second, whether the gap in one game shrinks with stronger play, as the ratio of missing pieces rose with strength for both engines (0.49, 0.56, 0.63 Bishops for Kairos at A, B and D).

## Games

Both runs use run S's book unchanged (`swap.g.gz`, 17,000 lines, 8 cells and a control, 1,000 openings per cell, each line played twice, 34,000 games), and run S's rules for which games count.

- **SF:** ftxi at commit 664277d, the faster copy that plays exactly the same moves (`ftxi_664277d_fast_v12.patch`; the workflow checks it against the original whenever it builds it, and otherwise takes the binary from the cache, where it is the one that passed that check for F3), `mcts`, 1 second per move, against itself, as in run F3. 40 shards.
- **S2:** Kairos as in run S, 100,000 positions per move ±15% at random, as at level D and run M2. 60 shards, since each game takes about ten times as long.

A shard starts no new pair after 5 h 20 min. The book is shuffled within each shard, so if a shard stops early, the games it played are a fair sample, and I report how many were played.

## Analysis (`scripts/odds_swap.py`)

- `report` on each run, unchanged from run S: gains per cell, and the **main tests** of each run, Rook minus Bishop and Rook minus Knight, two-sided, 5%, Holm's correction over the two within the run.
- `compare` (added before these runs, checked to give zero for run S against itself): the two tests in S2 minus S, in one fit so that the same opening stays one cluster across the runs. This is the **planned comparison** of S2, two-sided, 5%, Holm over the two tests.
- Exploratory, and called that: SF minus S with `compare` (different engines, so a difference says nothing about strength), each cell, each direction and each colour.

## What I will conclude

**SF:**
- Rook minus Knight negative: the Rook is below the Knight for both engines once both sides have the same number of pieces, and the "only Kairos" caveat of Sections 17.7 and 21 goes.
- Rook minus Knight not different from zero, or positive: the Rook-Knight order depends on the engine, as the missing-piece runs said, and the caveat stays.
- Rook minus Bishop negative: the Rook below the Bishop holds for ftxi in a balanced game too. Not negative: the ftxi result from missing pieces doesn't carry over, and I say so.

**S2:**
- Both main tests are read as in run S.
- S2 minus S positive (a smaller gap at the higher strength): the Rook's deficit in one game shrinks with stronger play, as the ratios did, and the values of Section 17 are values at a given strength.
- Not different from zero: the gap in one game doesn't move with strength, even though the ratio of missing pieces did.
- Negative: the gap grows with strength. This is possible even with a rising ratio, because all costs grow in Elo with strength. With missing pieces, Rooks minus Bishops was −74 Elo at level B and −81 at level D, while the ratio rose from 0.56 to 0.63. So I will compare S2 with S both in Elo and as a share of the costs at levels B and D.
