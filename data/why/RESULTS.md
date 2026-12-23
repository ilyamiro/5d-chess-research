# Run Y: why runs M and W disagreed with two timelines

Plan: [`PROTOCOL.md`](PROTOCOL.md), written before any game (SHA-256 in `NEXT_STEPS.md`). Four GitHub runs on the fork's `odds` branch, 19 December 2026: Y1 50413114811, Y2 50413176006, Y3 50413234561, Y4 50413295337. Kairos against itself at 10,000 positions per move, EvalBlend 75. All 410,968 planned games were played; protocol errors 275 (0.07%), left out.

Reports: [`report_Y.txt`](report_Y.txt) (`scripts/why_runs.py report data/why data/why`) and [`report_Y_explore.txt`](report_Y_explore.txt) (`scripts/why_runs.py explore data/why data/why`, exploratory). Numbers for Figure 14: `Y_numbers.json`.

## Main tests (Holm over three)

| Test | Elo (95% interval) | Holm p |
|---|---|---|
| 1. Y1, W's positions minus M's, same night | +20.8 (8 to 33) | 0.0042 |
| 2. M's positions, Y1 minus run M | +12.4 (1 to 24) | 0.066 |
| 3. Y2, holdout pool minus old pool | +2.1 (−6 to 10) | 0.59 |

## Secondary

- 4. Y2, other timeline also must, minus not: −10.9 (−21 to −1), Holm p 0.028.
- 5. Y2, other not must, full board (R, N and B) minus not: −36.2 (−47 to −26), Holm p 2.9e-11.
- W's positions, Y1 minus run W: −12.2 (−20 to −4), p 0.0035. Run W minus run M on the same positions: +45.3 (30 to 60).
- Mean cost under one rule, both pools: one timeline 154.9, two 79.6, three or more 44.1 Elo. Shares 0.51 (0.48 to 0.55) and 0.28 (0.26 to 0.31); an average per board predicts 0.5 and 0.287 (mean of 1/active in Y4; mean active 3.83).
- Rook in Bishops 0.65, 0.53, 0.49; Knight 0.89, 0.96, 1.16 (intervals in the report).

## Exploratory

- Same night, both rules applied to both sets (full board, other timeline not must), within the kind of other timeline: W minus M +10.3 (−5 to 25). The same comparison in runs M and W: +29.4 (12 to 47).
- Search depth and game length on the same positions are equal across nights (M's positions 4.173 plies and 20.0 actions in both run M and Y1; W's 4.36 and 20.6 in both).

## Conclusion

The 41 Elo gap between runs M and W with two timelines was about half chance, picked out because it was the largest disagreement, and about half the two selection rules (full boards and a second must board both lower the cost). With one rule, a piece's cost falls like an average per board from the first step on.

## Why the first runs moved (checks after the report)

The change between runs M/W and Y1 is about 3.4 standard errors. [`nights/README.md`](nights/README.md) checks everything that could make two nights differ (identical binaries for W and Y, settings, CPU dispatch, machines, state kept between games, pair dependence, identical lines across runs, interval calibration on Y1's two copies). All came back clean, so it is chance, about once in 120 counting the comparisons among which it was noticed.


## Run Z, exact replays (19 December, evening)

Plan `PROTOCOL_Z.md` (SHA-256 7f129b2e…). All eight runs succeeded; 776,110 games, protocol errors 511 (0.07%). Build logs: ZM1-3 used run M's binaries (kairos 25309cc0…, sprt 9a8e3501…), ZW1-3 and ZY1-2 run W's (0db3b319…, 8020feb9…). Report `report_Z.txt`, games `Z/`.

- Main test, W-M gap, exact replays minus Y1 setup: -1.1 Elo (-10 to 8), p 0.8. Exact gap 24.5 (13 to 36), Y1 setup 25.6 (14 to 37).
- Secondary (Holm 1 each): W side +0.8 (p 0.76), M side +1.9 (p 0.59), replicate agreement chi2 2.95 on 6 (p 0.81).
- Replays: M 60.6 / 67.7 / 69.5 (run M 55.2); W 89.3 / 90.2 / 91.8 (run W 100.6); ZY gaps 23.2 and 28.0 (Y1 20.8).
- Decision by the plan: chance. The original runs M and W were each off in the direction that widened the gap; no replay reproduces them, and the intervals are right.

## Note added on 24 December 2026

The comparison with an average per board depends on the scale. These costs come from average scores, and positions with more timelines are more decided before anything is removed. With a starting advantage for every position of run Y the shares are 0.64 to 0.84 with two timelines and 0.48 to 0.68 with three or more (exploratory, `scripts/starting_advantage.py`, `data/why/report_starting_advantage.txt`).
