# Run Y, why runs M and W disagree about a piece with two timelines: protocol

Written 19 December 2026, about 00:50, before any game of this run was played. The SHA-256 of this file is in NEXT_STEPS.md and in the commit messages of the four runs on the fork's `odds` branch.

## The question

Taken from the last board of a board its owner must move on, a Rook, a Knight and a Bishop cost on average 56 Elo with two timelines in run M and 97 in run W, while with one timeline (169 and 160) and with three or more (45 and 42) the two runs agree. Before this file I looked at the existing games (exploratory, `scratchpad` analysis, recorded in NEXT_STEPS.md):

- 20% of M's two-timeline positions have the other timeline also a board that must be moved on, where a piece costs 21 Elo. W's rule excludes them.
- W's positions on boards that still hold a Rook, a Knight and a Bishop (M's rule) cost 88 Elo, the others 120.
- After matching on these two and on material, stage, material balance and the age of the newest timeline, M is still 27 to 29 Elo below W (95% interval about 9 to 46). The source set of the holdout games, whether the game later reaches three timelines, and the settings of the two runs (same engine, same runner, 10,000 positions per move) do not explain it.

So two explanations are left. (A) Chance or the conditions of the night M ran: M's two-timeline estimate is low by luck. (B) The positions differ in a way my descriptions don't capture, for example because the two pools of games differ.

## Runs

All at 10,000 positions per move, Kairos against itself with the network (EvalBlend 75), every line played from both sides, as in runs M and W. Positions that occur twice (Kairos repeated some games) are kept only once. Builder `odds_why` (`data/why/odds_why.rs`, also on the `odds` branch), books by `scripts/why_runs.py book`, seed 20261219.

- **Y1, M and W again.** M's 1,971 and W's 5,761 two-timeline positions, the position with nothing taken and every 'now' cell of a Rook, Knight or Bishop taken from a board that must be moved on (M three cells, W one), mixed in one book, every line played four times. 77,624 games.
- **Y2, new positions with two timelines.** From both pools, M's old pool (`games.tsv`) and the holdout games, one position per game drawn by one rule: after action 8, not in check, Kairos's score within ±50, a board the side must move on with at least one of its Rooks, Knights or Bishops. On one such board, at random, one piece of each kind that is there is taken from the last board only. 10,742 and 10,903 positions, 154,102 games. Each position carries a description (the kinds of the other timelines, the material, the age of the timelines, who made them, the offsets of the tips, whether the game later has three or more active timelines).
- **Y3, one timeline**, the same rule, at most 4,000 per pool: 7,572 positions, 59,110 games.
- **Y4, three or more timelines**, the same rule: 16,552 positions, 120,132 games.

They are pushed in this order, so that if time runs out it is Y4 that is cut. A shard starts no new pair after 5 h 20 min, and I report how many games were played.

## Analysis (`scripts/why_runs.py report`)

The cost of a kind of piece in a set of positions is the log-odds of the side to move's score with nothing taken minus that with the piece taken, over the same positions, in Elo, with standard errors clustered by position. The mean cost gives the Rook, the Knight and the Bishop equal weight.

**Main tests, Holm's correction over the three, two-sided at 5%:**

1. Y1: the mean cost with two timelines on W's positions minus that on M's positions. (If the positions differ, this repeats about −41 Elo.)
2. Y1 against M: the mean cost on M's positions in Y1 minus that in run M, clustered by the same positions. (If M was low by chance or by the conditions of its night, this is positive.)
3. Y2: the mean cost in holdout positions minus that in old-pool positions. (If the pools differ, this is not zero.)

**Secondary, Holm's correction over the two:**

4. Y2, both pools together: positions where the other active timeline is also a board that must be moved on, minus the others.
5. Y2, both pools together, other timeline not one that must be moved on: positions whose board has a Rook, a Knight and a Bishop of the side, minus the others.

Also secondary: W's positions in Y1 minus run W (as test 2), and the mean costs of Y3 and Y4 per pool, with Y2 as shares of Y3.

**Exploratory, and called that:** M's and W's rules rebuilt inside each pool of Y2 (M's rule: the board has all three kinds; W's: the other timeline isn't one that must be moved on), and how much of the 41 Elo each explains; the matched comparison of the existing games repeated on Y2; every description of a position against the cost; the same for Y3 and Y4.

## What I will conclude

- **Test 1 near −41 and test 2 near zero:** M's and W's positions really differ. Then test 3 says whether it's the pool, and tests 4 and 5 and the exploratory part say which feature of the positions.
- **Test 1 near zero, or test 2 positive:** run M's two-timeline value was low by chance or by the conditions of its night, and the paper says so. Then the first step from one timeline to two is the one Y2 and Y3 give.
- **In between:** I report how much of the 41 Elo each part takes.

Protocol errors are left out and counted. If they are more than 1% of a run, I also count each as a loss for the side that caused it.

## Limits written down before the games

- One engine at one strength. The descriptions are recorded, not assigned at random, so the exploratory part can only point at a feature, not prove it.
- Y1 repeats run M's positions with new games but on another night, so a difference between nights and chance can't be told apart by test 2 alone. Test 1 compares M's and W's positions on the same night.

## What was done before this file

The exploratory analysis above, on the games of runs M and W only. The candidates and books of Y were built (`odds_why build`, which drew 62,327 positions from the old pool and 59,471 from the holdout), and none of their games has been played.
