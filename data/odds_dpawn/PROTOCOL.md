# Run P, the d-Pawn against a ten times stronger opponent: protocol

Written 18 December 2026, before any game of this run was played. 20 test games were played on my computer to check for errors and that the stronger side really searches deeper (mean depth 8.5 against 5.7). I looked at how they ended, and the score of one of them was printed by mistake. The SHA-256 of this file is in the commit message of the run on the `odds` branch, so a later change would show.

## Why

For Kairos a side that starts without its d-Pawn scores better than with it (−120 Elo at level B, −191 at D), while for ftxi it scores worse (+77 and +66). The second Gemini report suggested that self-play could share blind spots. If both sides miss the same punishment of an early Queen, the side without the d-Pawn gets away with it. Level D doesn't test this, since both sides search deeper there. Here only one side does.

## Games

- Engine: Kairos from the `odds` branch of the fork, as in run S, against itself, one thread, 64 MB hash. NEW searches 100,000 positions per move and BASE 10,000, both ±15% at random (`sprt --nodes-new`, added for this run; nothing else in the engine changed).
- Lines: from level B's book, the control and the cells without the d-Pawn and without the f-Pawn, for White and for Black, 1,000 openings each, 5,000 lines (`scripts/odds_dpawn.py book`). Every line is played twice, NEW as White and NEW as Black, so 10,000 games. In half of the games the side without the Pawn is the stronger one.
- The f-Pawn is there as a comparison, since its cost is positive at every level.

## Analysis (`scripts/odds_dpawn.py report`)

- Cost of a Pawn with a given gap in strength: minus the mean over both colours of the change in log-odds of the side without it, against the side of the same colour and the same strength in the control games, in Elo. So the gap in strength cancels. Standard errors are clustered by opening, also between cells.
- **Main tests:** (1) the cost of the d-Pawn when the side with all its Pawns is the stronger one; (2) the difference between that cost and the cost when the side without the d-Pawn is the stronger one. Two-sided, 5%, Holm's correction over the two.
- Exploratory, and called that: the same for the f-Pawn, each colour on its own, and the comparison with levels B and D.
- Games that end in a protocol error, an illegal action or a missing move are left out and counted. Nothing else is left out.

## What I will conclude

- Test 1 positive, or not different from zero, and test 2 positive: a stronger opponent punishes the missing d-Pawn, so the negative value at levels B and D needs both sides to miss the same thing. That supports the shared blind spots.
- Test 1 clearly negative: the side without the d-Pawn does better even against an opponent that searches ten times as much, and blind spots shared by equal searches can't be the whole reason.
- If the f-Pawn's difference has the same size as the d-Pawn's, the change comes from the gap in strength in general and not from the d-file.
