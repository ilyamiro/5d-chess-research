# Run W, where a piece is worth most: results

Plan: [`PROTOCOL.md`](PROTOCOL.md) (SHA-256 ed1eb573378e0ba0ca09c33dab31115712649b5fc058ca4c02b4cbc8c579d90f, recorded before any game). GitHub run 50369124982 on the fork's `odds` branch, 60 shards, finished 18 December 2026, 20:44 UTC. Games `W.jsonl.gz`: 105,348 (all 52,674 lines played twice), of which 82 ended in a protocol error (0.08%, below the plan's 1%) and were left out. Reports: [`report_W.txt`](report_W.txt) (`piece_values.py report`), [`report_W_more.txt`](report_W_more.txt) (`piece_values.py more`, secondary and exploratory). Paper: Section 19, Figures 14 and 15, Tables 33 and 34.

## Main tests (Holm over the three), all pass

- Must minus wait: +19.7 Elo (12 to 27), Holm p 2.6e-07.
- Must minus may: +37.8 Elo (29 to 46), Holm p 1.3e-18.
- Centre minus rim: +52.7 Elo (38 to 67), Holm p 3.7e-12.

By the plan: a piece is worth more on a board where its owner must move now, and more in the centre.

## Replication of run M (Holm over the two), both pass

- Rook minus Bishop, two and more timelines: −36.5 Elo (−50 to −23), Holm p 3.1e-07.
- Rook minus Knight: −34.4 Elo (−49 to −20), Holm p 3.9e-06.

## Secondary, in Bishops ('must' boards, last board only)

| Timelines | Rook | Knight | Mean cost of R, N, B |
|:--|:--:|:--:|:--:|
| 1 | 0.65 (0.57 to 0.74) | 0.93 (0.83 to 1.04) | 160 Elo |
| 2 | 0.46 (0.34 to 0.60) | 0.96 (0.78 to 1.17) | 97 Elo |
| 3 or more | 0.82 (0.52 to 1.31) | 1.02 (0.63 to 1.64) | 42 Elo |

## Exploratory, found after the results

- As a share of the one-timeline cost, W gives 0.61 with two timelines and 0.26 with three or more; M (same last-board removal) 0.33 and 0.26, M2 0.43 and 0.22; an average per board predicts 0.50 and 0.29 (the mean of `1/active` in group 3, rather than `1/mean(active) = 0.26`). So run M's "steeper than an average" first step didn't replicate.
- Part of that: in W with two timelines, pieces on boards that still hold a Rook, a Knight and a Bishop (as M required) cost 88 Elo, others 120 (difference −32, −54 to −10).
- With three or more timelines a piece on a 'may' board costs nothing measurable (0 to 5 Elo); with two, the Rook costs about the same on every kind of board.
- Opponent's half minus own half: +52.9 Elo (34 to 71).
- By stage: flat with one timeline (163, 151, 155), rising with two (42, 83, 113) and three or more (20, 22, 50).
- 181 positions where the side is in check once the piece is gone cost 344 Elo on average.

## Limits

One engine against itself at 10,000 positions per move. A board or square isn't assigned at random, only the piece is removed at random.

## Note added on 24 December 2026

The comparison with an average per board depends on the scale. These costs come from average scores, and positions with more timelines are more decided before anything is removed. With a starting advantage for every position of run Y the shares are 0.64 to 0.84 with two timelines and 0.48 to 0.68 with three or more (exploratory, `scripts/starting_advantage.py`, `data/why/report_starting_advantage.txt`).
