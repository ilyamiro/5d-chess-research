# Missing-piece experiment with a second engine: protocol

Written 17 December 2026, after levels A, B and C of the Kairos experiment were known and level D was still running. Of ftxi, only about 140 test games from a handful of starting positions had been played, to check that the program works, and their scores per piece were not looked at. The SHA-256 of this file is in the commit message of the first ftxi run on the `odds` branch.

**Why:** all results so far come from Kairos, whose evaluation already contains opinions about pieces. [`ftxi/5dchess_engine`](https://github.com/ftxi/5dchess_engine) (commit `664277d`) is separate code by another author with another search. Its `mcts` mode plays random games to the end and counts who wins, so it has no piece values at all.

**Games:** as in [`PROTOCOL.md`](PROTOCOL.md), with the same openings, cases, repeats and 160-action limit. ftxi plays itself, with default settings. It can only be limited by time, so the strength depends on the runner's speed.

| Level | Time per move | Games per case |
|:--|:--:|:--:|
| F1 | 100 ms | 4,000 |
| **F2 (main)** | 1,000 ms | 4,000 |

**Analysis:** `scripts/odds_main.py report`, unchanged. The two main tests are again Rooks against Bishops and Rooks against Knights, at F2, two-sided, 5%, with Holm's correction. Everything else is exploratory.

**Limits known in advance**

- ftxi is much weaker than Kairos, with roughly a thousand playouts per move at F2. Weak play pulls all results towards 50%, so costs in Elo can't be compared between the engines. The order, the signs and the values in Bishops can.
- The openings were chosen as even by Kairos, not by ftxi.
- The games are refereed by Kairos's rules code, so a shared misunderstanding of the rules wouldn't show.

**What I will conclude**

- Rooks below Bishops and Knights at F2: the order isn't only an opinion of Kairos.
- No clear difference: undecided. It could be real or a result of weak play, and F1 against F2 shows which way it moves.
- Rooks above Bishops or Knights: the order depends on the engine, and the paper has to say so.
