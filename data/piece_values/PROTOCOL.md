# Run W, where a piece is worth most: protocol

Written 18 December 2026, before any game of this run was played. The SHA-256 of this file is in NEXT_STEPS.md and in the commit message of the run on the fork's `odds` branch, so a later change would show. The run is the experimental part of the full piece-value analysis (PAPER_PLAN.md, section 6). The rest of that analysis brings together results that already exist.

## Questions

1. **Which board.** With two or more timelines, is a piece worth more on a board where its owner must move now than on a board where it may move, or on one where the opponent moves next?
2. **Which square.** Is a piece worth more in the centre of its board than on the rim?
3. **Replication.** Do the main results of run M (the Rook below the Bishop and the Knight on a board its owner must move on, with two or more timelines) hold on games that no experiment has used?

## Positions

- **Source.** The holdout games of Section 16.2 (`data/holdout/`), standard start, with Kairos's own scores, leaving out every game that is also in the pool of runs M and M2: 47,105 games. None of them was used by any game-playing run.
- **Builder.** `odds_where` (`data/piece_values/odds_where.rs`, also on the fork's `odds` branch), seed 20261218. For each game and each number of active timelines (1, 2, 3 or more) it draws one position after action 8 where the side to move isn't in check and Kairos's own score is within ±50 of even. With one timeline, a board the side to move must play on needs two of its Rooks, Knights or Bishops. With more, that board needs one, and the side also needs one on the last board of another active timeline where it may move or where the opponent moves next. 58,216 candidates (`where_candidates.jsonl.gz`).
- **Cells.** From each kind of board ("must", "may", "wait") one Rook, Knight or Bishop of the side to move is taken from the last board only, as in a capture. The board is drawn at random among those of that kind, the kind of piece at random among those on it, and the square at random. With one timeline, two different pieces are taken from the "must" board, in two cells. Cells that would let the side to move capture a King at once are left out (11 of all candidates). Queens and Pawns are not taken.
- **Choice.** `scripts/piece_values.py book`, one position per game, the rarest group choosing first, as in run M: 4,000 positions with one timeline, 6,000 with two and 6,000 with three or more. 52,674 lines including the positions with nothing taken (`where.g.gz`, `where_positions.jsonl.gz`).

## Games

Kairos against itself as in run M, at 10,000 positions per move, with the network (EvalBlend 75). Every line is played twice. 60 shards on GitHub. A shard starts no new pair after 5 h 20 min, and I report how many games were played. Games that end in a protocol error are left out and counted. If they are more than 1% of the run, I also count each of them as a loss for the side that caused it.

## Analysis (`scripts/piece_values.py report`)

The cost of a piece is the log-odds of the side to move's score in the positions with nothing taken, minus that with the piece taken, over the same positions, in Elo, with standard errors clustered by position.

- **Main tests, Holm's correction over the three, two-sided at 5%:**
  1. "must" minus "wait": with two and with three or more timelines, the costs of Rook, Knight and Bishop with equal weight, and both groups with equal weight.
  2. "must" minus "may", the same way.
  3. Centre minus rim, on "must" boards, in all three groups. The centre is the 16 squares c3 to f6, the rim the 28 squares on the edge. The difference is taken within each group and kind of piece and then averaged with weights $n_a n_b / (n_a + n_b)$, where $n_a$ and $n_b$ are the numbers of positions behind the two costs, so that rare combinations (a Rook in the centre) count little. I fixed these weights after testing the script on random numbers, which showed that equal weights let the few central Rooks dominate, and before any game of this run.
- **Replication of run M, Holm's correction over the two:** Rook minus Bishop and Rook minus Knight on "must" boards, with two and with three or more timelines, both groups with equal weight.
- **Secondary:** the cost of each kind of piece in each group, on "must" boards, and in Bishops.
- **Exploratory, and called that:** the opponent's half of the board minus one's own half, weighted as in test 3; the costs by stage (8 to 19, 20 to 39, 40 and more actions played); each kind and group of the main tests on its own; whether the side is in check after the piece is taken.

## What I will conclude

- **Test 1 or 2 positive:** a piece is worth more on a board where its owner must move now, and a value for a piece should depend on its board and not only on its kind. Not different from zero: the kind of board doesn't matter measurably at this strength. Negative: the opposite, and I would look at why.
- **Test 3 positive:** pieces in the centre are worth more, as in normal chess. Not different from zero or negative: on these boards the centre doesn't matter, or matters the other way.
- **Replication:** both negative, run M holds on new games. Otherwise I report which part fails.

## Limits written down before the games

- The pieces are taken from positions that Kairos reached, and the kind of board, the square and the kind of piece depend on each other, which is why each test compares like with like and weights the parts.
- A square or a board is not assigned at random. The piece on it is removed at random, so the cost is causal, but a central piece may also stand in a different kind of position than a piece on the rim.
- Only the last board loses the piece ("now"), as in a capture. Run M showed that taking it from the past as well costs somewhat more.
- One engine at one strength, against itself.

## What was done before this file

I surveyed how often each kind of board has a piece of the side to move (in the old pool and in these games), built the positions, and ran the report on two sets of invented results: random scores, and scores where only "must" cells lose. Neither used any real game. No game of this run has been played.
