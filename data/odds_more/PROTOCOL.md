# Follow-up missing-piece games: protocol

Written 17 December 2026, after the results of the first experiment (`data/odds_main`, levels A to D and F1) and before any result of these runs was seen. 200 test games of run M were played on my computer to check for errors and speed, and I looked only at how they ended, not at who won. The SHA-256 of this file is in the commit message of the first run, so a later change would show.

All runs use Kairos from the `odds` branch against itself, with ±15% positions per move at random, one thread and 64 MB hash, as in the first experiment. Costs are minus the change in log-odds, in Elo, with standard errors clustered by position or opening. Games that end in a protocol error, an illegal action or a missing move are left out and counted.

## M: middle-game positions with 1, 2 and 3 or more timelines

- **Positions.** From 48,133 selected Kairos games (Turn Zero), one position per game, at random among those after action 8 where the side to move isn't in check, Kairos's own score in the game is within ±50 of even, and one board this side must play on has a Rook, a Knight and a Bishop of it. 2,000 positions each with 1, 2 and 3 or more active timelines.
- **Cases.** From this one board I take away one Rook, Knight or Bishop of the side to move, and also the Queen or a Pawn if there is one. The piece is drawn at random. "past" also takes it from the earlier boards of the same timeline, followed back move by move, as if it had never been there. "now" takes it only from the last board, as in a capture. Other timelines keep their copies. Positions where taking a piece would let the side to move capture a King at once were left out (0.3% or less).
- Every case of every position is played twice at 10,000 positions per move (run M), and for the first 400 positions per group at 100,000 (run M2, as far as time allows).
- **Main tests, run M, 2 and more timelines (both groups count the same), "past":** (1) Rook minus Bishop, (2) Rook minus Knight. Two-sided, 5%, Holm's correction over the two.
- Secondary: the same with 1 timeline, the change from 1 to more timelines, "past" against "now", and the Queen and the Pawn.
- **The Knight.** For each removed piece I counted its moves, captures, checks and double attacks before it was taken away. A regression of the points lost per game on the kind of piece is repeated with these counts. If the difference between the kinds gets close to zero, the counts explain it. This is exploratory.

## E and X: does the result come from Kairos's own piece values?

The same games as the main level B of the first experiment (same openings, 10,000 positions per move), with two changed engines. Both leave out the two fitted networks, the tables for normal chess and all terms about a single kind of piece.

- **E (equal):** Rook, Knight and Bishop have the same value everywhere, also in the search, and the same value per move.
- **X (chess):** Pawn 1, Knight 3, Bishop 3, Rook 5, Queen 9. This engine is biased against the result.
- Main tests: Rooks minus Bishops and Rooks minus Knights, Holm-corrected within each run.
- If the Rooks are still cheapest at E, Kairos's piece values can't be the reason. If they are at X too, the result holds even against the engine's opinion. If the difference disappears at E, the first experiment mostly measured what Kairos believes. The search and the rules are still Kairos's in both runs.

## K: why are the pieces near the King expensive?

In the first experiment, the h-Rook cost 82 Elo more than the a-Rook, and the other pieces show the same pattern. Exchanging the King and the Queen of both sides would only mirror the board, so it can't test anything. I use three other starts instead, at 10,000 positions per move, with the Rooks, Knights and Bishops missing one at a time, and 1,000 new openings each, chosen as before:

- **half:** White's King and Queen change places, Black's don't (the game's own "Half Reflected", on both starting boards). Now the pieces near the own King are far from the enemy King.
- **noqueen:** both sides start without a Queen.
- **nocastle:** nobody may castle.

Main tests, Holm-corrected over the three:

1. half: cost of the pieces near the own King minus the cost of those near the enemy King, over all three kinds. Positive means that guarding the own King matters more, negative that attacking the other one does.
2. noqueen: cost of the f-, g- and h-pieces minus the a-, b- and c-pieces. If the gap stays, the Queen isn't the reason.
3. nocastle: cost of the h-Rook minus the a-Rook. If the gap disappears, castling is the reason.

Everything else is exploratory and will be called that.
