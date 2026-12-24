# Missing-piece experiment: results

Last updated 18 December 2026. All levels are done: Kairos A to D, and ftxi at F1, F2 (with F2b, the openings F2 hadn't reached before GitHub stopped it) and F3 (a faster copy of ftxi that plays exactly the same moves, [`PROTOCOL_FTXI_F3.md`](PROTOCOL_FTXI_F3.md)).

Later experiments are in their own folders: equal and normal-chess piece values (E, X) and the King-side starts (K) and the pieces taken in the middle of the game (M, M2) in [`../odds_more/`](../odds_more/), a Rook against a Bishop or a Knight in one game (S, SF, S2) in [`../odds_swap/`](../odds_swap/), and the d-Pawn against a ten times stronger search (P) in [`../odds_dpawn/`](../odds_dpawn/). Where a piece is worth most (run W, by board and square) is in [`../piece_values/`](../piece_values/). Each has its protocol and its reports. The paper (Section 17) brings them together.

**Update, 24 December 2026: the rest of level D.** Run D2 played the 34,500 games that were missing (plan [`PROTOCOL_D2.md`](PROTOCOL_D2.md)). With all 46,000 games (`report_D_D2.txt`, `report_level_ratio.txt`) level D gives Rook 137, Knight 200, Bishop 214 and Queen 803 Elo, Rooks − Bishops −77 [−89, −64], Rooks − Knights −63 [−75, −50], and the Rook at 0.64 [0.60, 0.69] of a Bishop. The rise from level B is 0.08 [0.01, 0.15], p = 0.03. 819 games (1.8%) were left out, and counting all of them against the result leaves −54 and −33 Elo. The columns for D below are the first 11,500 games. The paper uses all 46,000.

- **Rules fixed in advance:** [`PROTOCOL.md`](PROTOCOL.md) (Kairos), [`PROTOCOL_FTXI.md`](PROTOCOL_FTXI.md) (ftxi), [`PROTOCOL_FTXI_NOTE.md`](PROTOCOL_FTXI_NOTE.md) (F2b) and [`PROTOCOL_FTXI_F3.md`](PROTOCOL_FTXI_F3.md) (F3).
- **Numbers for later use:** [`results_by_case.csv`](results_by_case.csv) has wins, draws and losses for every level, piece and side. `report_<level>.txt` has all intervals and tests.
- **All games:** `<level>.jsonl.gz`, with all moves and the engine's scores. They aren't in git. GitHub keeps its copies for 14 days.
- **To repeat the analysis:** `python3 scripts/odds_main.py report data/odds_main/B.jsonl.gz`, and `python3 scripts/odds_main.py table data/odds_main` for the CSV.

| Level | Engine | Search per move | Evaluation | Games | Left out |
|:--|:--|:--|:--|:--:|:--:|
| A | Kairos | 1,000 positions | 75% network | 46,000 | 3 |
| **B (main)** | Kairos | 10,000 positions | 75% network | 46,000 | 40 |
| C | Kairos | 10,000 positions | hand-written only | 46,000 | 92 |
| D | Kairos | 100,000 positions | 75% network | 11,500 | 189 |
| F1 | ftxi `mcts` | 100 ms | none, random playouts | 46,000 | 0 |
| **F2 + F2b (main for ftxi)** | ftxi `mcts` | 1,000 ms | none, random playouts | 46,000 | 1 |
| F3 | faster ftxi, the same moves | 1,000 ms | none, random playouts | 46,000 | 6 |

## 1. Main tests

The cost of a piece is how many Elo a side loses by starting without it. Brackets are 95% intervals.

| Difference | A | **B (main)** | C | D | **F2 + F2b** | F3 |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|
| Rooks − Bishops | −50 [−61, −38] | **−74 [−86, −62]** | −83 [−96, −70] | −81 [−106, −56] | **−18 [−28, −7]** | −15 [−25, −4] |
| Rooks − Knights | −45 [−56, −33] | **−65 [−77, −53]** | −37 [−50, −25] | −72 [−98, −47] | **+8 [−3, 18]** | −3 [−14, 8] |

Both main tests pass at B (Holm-corrected p below 10⁻²⁵), and the sign is the same at A, C and D. For ftxi only the first passes (Holm p 0.0015 at F2 + F2b, 0.015 at F3): the Rook is cheaper than the Bishop for both engines, but for ftxi the Rook and the Knight can't be told apart.

At D, 1.6% of the games were left out because the engine hung. I also counted all of them against the result, as losses without a Rook and wins without a Bishop or Knight. The differences are then −56 [−80, −32] and −47 [−72, −23], so the conclusion stays.

## 2. Average of both pieces of a kind

In Bishops:

| Piece | A | **B (main)** | C | D | F2 + F2b | F3 |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|
| Rook | 0.49 [0.40, 0.59] | **0.56 [0.51, 0.62]** | 0.59 [0.54, 0.64] | 0.63 [0.54, 0.73] | 0.65 [0.49, 0.84] | 0.74 [0.58, 0.92] |
| Knight | 0.95 [0.84, 1.07] | **0.94 [0.88, 1.02]** | 0.77 [0.72, 0.83] | 0.96 [0.85, 1.09] | 0.50 [0.35, 0.67] | 0.79 [0.63, 0.98] |
| Queen | 4.29 [3.88, 4.77] | **3.51 [3.26, 3.79]** | 2.27 [2.12, 2.43] | 3.85 [3.22, 4.54] | 3.05 [2.61, 3.62] | 2.97 [2.55, 3.49] |

In Elo:

| Piece | A | **B (main)** | C | D | F2 + F2b | F3 |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|
| Rook | 48 | **95** | 119 | 136 | 34 | 42 |
| Knight | 92 | **160** | 157 | 208 | 26 | 45 |
| Bishop | 98 | **170** | 202 | 217 | 51 | 56 |
| Queen | 418 | **595** | 458 | 834 | 156 | 167 |

Next to the two other methods in the paper:

| In Bishops | Missing piece (B) | Regression on Kairos games, one timeline | Geometry (Table 9, example with 5 timelines) |
|:--|:--:|:--:|:--:|
| Rook | 0.56 [0.51, 0.62] | 0.51 [0.30, 0.72] | 0.56 |
| Knight | 0.94 [0.88, 1.02] | 0.80 [0.67, 0.94] | 0.62 |
| Queen | 3.51 [3.26, 3.79] | 2.84 [2.25, 3.55] | 2.58 |

## 3. Every piece on its own (exploratory)

| Missing piece | A | **B** | C | D | F2 + F2b | F3 | B: score without it (White, Black) |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Rook a | 40 | **54 [43, 65]** | 110 | 62 [41, 84] | 26 | 35 | 42%, 42% |
| Rook h | 56 | **136 [124, 148]** | 128 | 210 [184, 236] | 41 | 49 | 30%, 32% |
| Knight b | 70 | **120 [108, 132]** | 122 | 119 [96, 142] | 18 | 37 | 32%, 35% |
| Knight g | 115 | **200 [187, 212]** | 192 | 298 [264, 332] | 34 | 53 | 25%, 24% |
| Bishop c | 89 | **155 [142, 167]** | 203 | 161 [136, 185] | 53 | 52 | 28%, 30% |
| Bishop f | 106 | **185 [172, 197]** | 201 | 273 [243, 303] | 50 | 61 | 26%, 25% |
| Queen | 418 | **595 [564, 626]** | 458 | 834 [713, 956] | 156 | 167 | 3%, 3% |
| Pawn a | −22 | **−34 [−45, −23]** | −33 | −39 [−60, −18] | −7 | −7 | 54%, 55% |
| Pawn d | −54 | **−120 [−133, −107]** | −92 | −191 [−220, −161] | 77 | 66 | 71%, 62% |
| Pawn f | 39 | **84 [73, 96]** | 34 | 86 [62, 110] | 48 | 30 | 37%, 39% |
| Pawn h | −7 | **−6 [−16, 5]** | −22 | −11 [−32, 11] | −4 | 1 | 52%, 50% |

With nothing missing, White scores 50.4% (A), 47.6% (B), 49.6% (C), 50.1% (D), 49.0% (F2 + F2b) and 49.9% (F3).

## 4. Conclusions

1. **On average a Rook is worth less than a Bishop and less than a Knight, for Kairos, and this is causal.** Nobody chose to lose the piece, so sacrifices can't explain it. This removes the biggest weakness of the regression.
2. **Two very different methods agree on the Rook.** It's 0.56 Bishops here and 0.51 in the regression. For the Queen and the Knight the missing-piece values are higher, and their intervals only just overlap those of the regression.
3. **The two Rooks shouldn't be treated as one piece.** With the network, the gap grows with depth. At D the h-Rook costs 210 Elo and the a-Rook 62. There the h-Rook even costs more than the c-Bishop (p = 0.006, uncorrected) and the b-Knight. So the average result comes mostly from the a-Rook. Without the network the two Rooks are close (110 and 128).
4. **The side of the board matters more the deeper Kairos looks.** From B to D, the pieces on the Queen's side (a-Rook, b-Knight, c-Bishop) hardly change, while those on the King's side go from 136 to 210, 200 to 298 and 185 to 273. Guarding the King is a likely reason, but it isn't tested. On each side separately, the Rook is still the cheapest of the three.
5. **The low value of the Rook isn't just an effect of fast games.** With 100 times the search, the gap to the Bishops doesn't shrink in Elo. In Bishops the Rook goes 0.49, 0.56, 0.63. The intervals overlap, but a slow rise with depth is possible and should be mentioned.
6. **Knight against Bishop isn't settled.** They are about equal with the network (0.94) and clearly different without it (0.77). The paper shouldn't give one number without this range.
7. **The Queen depends most on the evaluation,** from 2.3 to 4.3 Bishops. "More than two Bishops" is safe for Kairos, a precise number isn't.
8. **The Pawn can't be the unit.** At B its cost goes from −120 to +84 Elo depending on the file. Use the Bishop.
9. **The results aren't simply a copy of Kairos's opinion.** At its first move in B, Kairos scores the position without the h-Rook as clearly worse than the one without the g-Knight (about −104 against −51 on its own scale, from the side without the piece). In the games it's the other way round, 136 against 200 Elo. The evaluation still guides every move, so a second engine is needed.
10. **The fast ftxi level can't answer the question.** At 100 ms, only the Queen (92 Elo), the f-Pawn (78) and the d-Pawn (43) cost something. Rooks, Knights and Bishops are all between −13 and 1 Elo, and neither main test finds a difference (p = 0.19 and 0.42). The engine is too weak there for the other pieces to matter. This neither supports nor contradicts Kairos. F2 is the planned main level.
11. **At ftxi's main level the Rook is cheaper than the Bishop, but not than the Knight.** F2 + F2b and F3 both pass the first main test (−18 and −15 Elo) and not the second (+8 and −3). ftxi has no piece values at all and plays the same openings, so the Rook below the Bishop isn't only Kairos's opinion. The Rook below the Knight is, as far as these games go. Run SF (`../odds_swap/`) measures the same in a balanced game. ftxi's pieces cost much less in Elo than Kairos's (a Bishop 51 against 170 Elo), as ftxi is the weaker engine, and its Rook's share rises with strength too (0.65, 0.74).

## 5. Notice: the strange d-Pawn

**A side without its d-Pawn scores better than one with it.** It's 71% for White and 62% for Black at B, the sign is the same at all four Kairos levels, and it grows with depth (54, 120 and 191 Elo at A, B and D). The a-Pawn shows a weaker version of the same thing.

What the games at B show, compared with games where nothing is missing:

| | Without the d-Pawn (White, Black) | Nothing missing (White) |
|:--|:--:|:--:|
| The Queen moves in the side's first 4 own moves | 74%, 60% | 43% |
| This side makes the first move to another board | 66%, 61% | 50% |
| Length of the game in actions | 30, 37 | 47 |

This fits the idea that the missing Pawn opens the Queen's line, also into the past, so the attack comes first. It doesn't prove it. Other things to keep in mind:

- **ftxi disagrees.** Missing the d-Pawn costs it 43 Elo at F1, 77 at F2 + F2b and 66 at F3, as one would normally expect. *(Note: this early reading—that the effect belonged to Kairos rather than to the starting position—was later overturned by the follow-up runs and replay analysis in `../odds_dpawn/RESULTS_DP.md`, which traced the wins to an early time-travel attack on f7/f2 that Kairos finds when searching deeply enough and ftxi never plays.)* In Kairos it shrinks to −55 when its piece values are replaced (runs E and X), and a ten times stronger search for the full side doesn't punish the missing Pawn either (run P, `../odds_dpawn/`).
- The openings for this case never move either d-Pawn, so the other side starts with its d-Pawn still at home.
- **It doesn't mean that a d-Pawn is bad.** It means that an open d-file at the start is worth more than the Pawn, for this engine.

A test would be to compare "no d-Pawn" with "d-Pawn already on d4". F2 and F3 agree with F1. The f-Pawn games are also short (34 and 33 actions), but there the side without the Pawn loses, which fits an open line towards its own King.

## 6. Limits

- Each engine plays itself. Two engines now agree on the Rook below the Bishop but not on the Rook below the Knight. The results say what pieces are worth to these engines, not to humans.
- The piece is missing from the first move. The value late in the game, or with several timelines, can be different.
- Elo isn't perfectly additive, so "0.56 Bishops" compares two costs. It doesn't say that two Rooks can be traded for one Bishop.
- The openings are random, so they aren't what strong players would choose.
- Games were left out when the engine hung. It's at most 0.2% at A to C and 1.6% at D (3% for the g-Knight). At C, 30 of the 92 were Queen games.
- Everything in Sections 3 to 5 is exploratory. Only the two tests in Section 1 were fixed in advance.
