# Missing-piece experiment: protocol

Written 17 December 2026, before any game of this experiment was played. Only the pilot (`data/odds_pilot`) had been seen. The SHA-256 of this file is in the commit message of the first run on the `odds` branch, so a later change would show.

## Games

- Engine: Kairos at commit `dc02a64` of the fork, against itself, one thread, 64 MB hash. Each search gets the stated number of positions ±15% at random, so repeated openings give different games.
- Start: Turn Zero, 8×8. The piece is missing on both starting boards (turn 0 and turn 1). A game without a result after 160 actions past the opening is a draw.
- Cases: Rooks a and h, Knights b and g, Bishops c and f, the Queen, Pawns a, d, f and h, each missing once for White and once for Black. A control has nothing missing.
- Openings: 4 random legal actions (2 per side) that stay on their own board, kept if Kairos scores the normal position within ±50 of even (mean of two searches of about 10,000 positions). For each case I take the first 1,000 that move no piece from or to the square, for either side, and that are legal without the piece. White's and Black's games use the same 1,000.
- Each opening is played twice per side, so a full level has 4,000 games per case and 2,000 for the control.

## Levels

| Level | Positions per move | Evaluation | Games per case |
|:--|:--:|:--|:--:|
| A | 1,000 | default (75% network) | 4,000 |
| **B (main)** | 10,000 | default | 4,000 |
| C | 10,000 | hand-written only (`EvalBlend` 0) | 4,000 |
| D | 100,000 | default | as many as time allows, at least 1,000 if possible |

The size of D is decided from the speed of the runners, not from results.

## Analysis (`scripts/odds_main.py report`)

- Cost of a piece: minus the mean of the log-odds of the score without it, as White and as Black, in Elo. Standard errors are clustered by opening, also between cases.
- **Main tests, at level B:** (1) the mean of the two Rooks against the mean of the two Bishops, (2) the mean of the two Rooks against the mean of the two Knights. Two-sided, 5%, Holm's correction over the two.
- Levels A, C and D use the same two tests to check whether the result depends on depth or on the evaluation. They can't replace B.
- All other comparisons (single pieces, Pawns, values in Bishops, change with depth) are exploratory and will be called that.
- Games that end in a protocol error, an illegal action or a missing move are left out and counted. Nothing else is left out.

## What I will conclude

- Rooks below Bishops at B, and the same sign at A, C and D: the order in the paper holds without the sacrifice problem.
- Only one of the Rooks is cheap: the paper has to separate the two Rooks.
- The difference shrinks clearly from A to D: the low value is partly an effect of fast games.
- No difference at B, or Rooks above Bishops: the regression is misleading even with one timeline.
