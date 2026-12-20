# Run S, a Rook against a Bishop or a Knight in one game: protocol

Written 18 December 2026, before any game of this run was played. Only 136 test games were played on my computer to check for errors, and I looked only at how they ended, not at who won. The SHA-256 of this file is in the commit message of the run on the `odds` branch, so a later change would show.

## Why

The first experiment measured each piece by its absence, so the Rook's value relative to the Bishop is a ratio of two large handicaps, at scores of about 30%. The second Gemini report suggested balanced starts instead, where one side has a Bishop (or a Knight) where the other side has a Rook. Both sides then have the same number of pieces, the scores stay near 50%, and the difference between the two pieces is measured directly. It also checks whether the costs of missing pieces add up. If they do, the result should be close to level B's Rook minus Bishop (−74 Elo) and Rook minus Knight (−65 Elo).

## Games

- Engine: Kairos from the `odds` branch of the fork, the same program as runs E, X, K and M, with its own evaluation (nothing changed), against itself, one thread, 64 MB hash, 10,000 positions per move ±15% at random, as at level B.
- Start: Turn Zero, 8×8. One side has one piece replaced by another on the same square, on both starting boards. The other side is normal.
- Cells, each once for White and once for Black:
  - a Bishop on a1 or h1 instead of the Rook, a Rook on c1 or f1 instead of the Bishop;
  - a Knight on a1 or h1 instead of the Rook, a Rook on b1 or g1 instead of the Knight;
  - a control with nothing replaced.
- The new piece has no right to castle. So a side with a Bishop or a Knight in a corner can't castle on that side, while a Rook on a minor piece's square leaves castling as normal, since that square has to be emptied in both cases.
- Openings: the pool, the evaluations and the rules of the first experiment (`scripts/odds_main.py book`). Within ±50 of even, no move from or to the square or the same square of the other side, legal for both sides. The first 1,000 per cell, the same for White and Black. Built by `scripts/odds_swap.py book`; the file is `swap.g.gz`, 17,000 lines.
- Each line is played twice, so 4,000 games per cell and 2,000 for the control, 34,000 in all.

## Analysis (`scripts/odds_swap.py report`)

- Gain of a cell: the mean of the log-odds of the score of the side with the replaced piece, as White and as Black, in Elo. Positive means the new piece is worth more on that square than the old one. Standard errors are clustered by opening, also between cells.
- **Main tests:** (1) Rook minus Bishop, the mean of minus the gains of "Bishop on a1" and "Bishop on h1" and the gains of "Rook on c1" and "Rook on f1"; (2) Rook minus Knight, the same with the Knight cells. Two-sided, 5%, Holm's correction over the two.
- Exploratory, and called that: each direction on its own (the Rook on the minor piece's square is the one without the castling difference), each square, each colour, and the comparison with level B on the same squares.
- Games that end in a protocol error, an illegal action or a missing move are left out and counted. Nothing else is left out.

## What I will conclude

- Both differences negative: the Rook is worth less than the Bishop and the Knight in a balanced game too, and the result doesn't depend on measuring by absence.
- Close to −74 and −65: the costs of missing pieces add up. Much smaller: they don't, and the ratios from missing pieces overstate the gap.
- A difference between the two directions: the square matters, and the direction with the Rook on the minor piece's square is the cleaner one, since castling is unchanged there.
- No difference or a positive one: the Rook result comes from measuring by absence and doesn't carry over to a game between equal numbers of pieces.
