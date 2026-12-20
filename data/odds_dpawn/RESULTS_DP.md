# Why a side without its d-Pawn plays better: results (19 December 2026)

Plan: `PROTOCOL_DP.md` (SHA-256 d28161be…, in every run's commit message). Games: `DC`, `DN`, `DNX`, `DK`, `DX` `.jsonl.gz` here (10,000 games each); `DN100` (2,500 games, 55 protocol errors) `DC100` (2,500 games, 26 protocol errors) and `DD` (2,500 games, 416 protocol errors, see below) are in. Report: `scripts/odds_dpawn2.py report data/odds_dpawn`. The attack analysis is exploratory and was not in the plan: `scripts/replay5d.py` (a small replayer, checked against 152,567 moves of level B with no inconsistency), `scripts/odds_dpawn_attack_share.py`, `scripts/odds_dpawn_mine.py`. Deep searches and exact mate checks: `deep/`.

## The answer in one paragraph

The missing d-Pawn opens two lines at once, on every board including the earliest ones: the c1-Bishop's diagonal and the Queen's file. The side without the Pawn can then hit f7 (f2 for Black) on turn 1 or 2 of the past, where the opponent's position is frozen and only the King guards it: a Bishop goes c1-f4 and then jumps back three turns to take on f7, or the Queen does the same from d5 or f3, and after the King takes back, Qd1-d5 gives check on the new timeline, which works only because d2 is empty there too. Kairos plays this in about 40% of its White games and 20% of its Black games without the d-Pawn, at every level and with every evaluation, and wins 90% to 100% of them. In sampled positions a deep search finds a forced mate (mate in 5, twice; mate in 1 once), and the end of one of them was checked by an exact search of every defence. The same open lines also expose the side's own King on e1 (the a5-e1 diagonal). A weak player loses more from that than it gains: ftxi never plays the attack (0 of 12,000 games), and Kairos at 50 positions per move is punished by ftxi along the diagonal. So the d-Pawn result isn't an opinion of Kairos's evaluation; it is a concrete tactic of the starting position that needs a search deep enough to find a time-travel combination, which is why it grows with search (−54, −120, −191 Elo at A, B, D) and why ftxi shows the normal sign.

## Main tests

| Test | Result | Holm p |
|:--|:--|:--:|
| 1a. d-Pawn in DN (no mobility terms) | −121.6 Elo (−135 to −108) | 3e-67 |
| 1b. DN minus DC | −22.0 (−37 to −7) | 0.01 |
| 2. DNX, d minus f, side without it has mobility terms minus hasn't | +143.6 (114 to 173) | 8e-21 |
| 3a. DX, d minus f, ftxi lacks it against Kairos | +94.5 (67 to 122) | 3e-11 |
| 3b. DX, d minus f, Kairos lacks it against ftxi | +8.4 (−13 to 30) | 0.45 |

- **1a, 1b:** the d-Pawn stays negative without the mobility terms, a little more so. By the plan, the mobility terms aren't needed. My hypothesis from the static evaluation (Kairos counts the open lines as about three Pawns) is wrong as an explanation of the games.
- **2:** positive, which by the plan's rule would mean "mostly through the side with the Pawn". I don't read it that way. The attack is played equally often and wins equally often whichever side has the mobility terms (41% and 39% of White games, 94% and 96% won). A forced tactic lifts the weaker side's log-odds far more than the stronger side's, and the f-Pawn, which has no such tactic, can't cancel that. So test 2 measures the gap in strength, not where the beliefs sit. This departs from the plan and is said here.
- **3a:** ftxi gains nothing from the open d-file against Kairos (d-Pawn +79, f-Pawn −16 in that role). By the plan, Kairos's defence is not the reason. ftxi never plays the attack.
- **3b:** against ftxi, Kairos at 50 positions loses as much from a missing d-Pawn as from a missing f-Pawn (d +109, f +101), against −34 for the d-Pawn when it plays itself at the same level (DK). It still plays the attack in 23% of its White games and wins 89% of those, but in the others it scores 0.57 against 0.74 with nothing missing, because ftxi attacks its King along the a5-e1 diagonal (27% of games against 12% normally; Kairos then scores 0.13).

## Exploratory numbers

Cost of the Pawns, Elo (positive = the side without it scores worse):

| Run | d-Pawn | f-Pawn |
|:--|:--:|:--:|
| DC, hand-written evaluation, 10,000 | −99.6 (−113 to −86) | +33.1 |
| DN, no mobility terms, 10,000 | −121.6 | −24.9 |
| DN100, no mobility terms, 100,000 | −175.4 (−204 to −147) | +13.0 |
| DC100, hand-written evaluation, 100,000 | −164.7 (−194 to −136) | +80.3 |
| DD, Kairos with network, 1,000,000 | −219.2 (−253 to −185) | +72.4 |
| DK, Kairos at 50 | −33.6 (−48 to −19) | +136.4 |
| DX, Kairos lacks it, against ftxi | +108.9 (87 to 131) | +100.5 |
| DX, ftxi lacks it, against Kairos | +79.0 (52 to 106) | −15.5 |

DC repeats level C (−92 and +34 then). At 100,000 positions the mobility terms barely matter: DN100 minus DC100 is −10.7 Elo (−39 to +18), against −22.0 at 10,000 (test 1b). The search makes the d-Pawn cheaper by 65 Elo with them (DC100 minus DC, −94 to −36) and by 54 without them (DN100 minus DN).

DD, Kairos at 1,000,000 positions, continues the depth trend (−54, −120, −191, −219 at 1,000 to 1,000,000). Its protocol errors (an engine timed out) ended 416 of 2,500 games, unevenly: 105 of 1,000 without the d-Pawn, 201 of 1,000 without the f-Pawn, 110 of 500 controls. The attack games end early, so dropping the errors flatters the d-Pawn. Bounds for the d-Pawn cost with the errored games counted: as draws −191.0, all lost by the side without it −144.6, all won −245.0. The sign holds in every case.

The early attack (a time-travel capture on f7 or f2 in the side's first three engine actions), share of games and score with and without it:

| Games | Side without d-Pawn | Attack | Score with | Score without | Control, same colour |
|:--|:--|:--:|:--:|:--:|:--:|
| B (10,000) | White | 38% | 0.980 | 0.540 | 0.476 |
| B | Black | 17% | 0.944 | 0.558 | 0.524 |
| D (100,000) | White | 42% | 1.000 | 0.663 | 0.501 |
| D | Black | 11% | 1.000 | 0.649 | 0.499 |
| P, weaker side against 10× search | White | 33% | 0.927 | 0.210 | 0.066 |
| P, weaker side | Black | 8% | 0.753 | 0.168 | 0.061 |
| DC | White | 39% | 0.949 | 0.530 | 0.478 |
| DN | White | 42% | 0.948 | 0.566 | 0.474 |
| DN100 | White | 45% | 0.978 | 0.623 | 0.468 |
| DC100 | White | 43% | 0.981 | 0.613 | 0.513 |
| DC100 | Black | 13% | 1.000 | 0.615 | 0.487 |
| DD (1,000,000) | White | 43% | 1.000 | 0.689 | 0.528 |
| DD | Black | 12% | 1.000 | 0.694 | 0.472 |
| DK (50) | White | 30% | 0.886 | 0.403 | 0.467 |
| DX, Kairos against ftxi | White | 23% | 0.886 | 0.569 | 0.742 |
| F3, ftxi against itself | White | 0% | | 0.385 | 0.498 |

With nothing missing the same capture happens in 1% to 5% of games, except at 50 positions (DK, 11% of White and 21% of Black games). Black without the d-Pawn attacks in 11% to 21% of games across the self-play runs (DC 19%, DN 21%, DK 19%, DN100 15%, DC100 13%, DD 12%). The most common openings of White without the d-Pawn at level B are Bc1-f4, B(f4)×f7 on turn 1, Qd1-d5 (276 games, all won) and Qd1-d5, Q(d5)×f7 on turn 2, Qd1-d5 (177 games, 99%). In those games White gives away material, net 2.5 Pawns in the first ten actions, and still scores 0.71.

## Deep searches (`deep/`, one thread, 20 million positions each, level D games)

Of six games with the attack, before the capture (White to move): mate in 5 (game 16, B(f4)×f7 on turn 1), mate in 5 (game 10, Q(f3)×f7 on turn 1), mate in 1 (game 244), +430, +73, and one search (game 190, many timelines) that did not finish in 1,500 s. After the capture the defender scores −377, −357 and −78. In both mates in 5 the line is the capture, K×f7, then Qd1-d5 check on the new timeline. The exact search (`ktools matex`, every defence, no pruning) confirms the mate in 2 at the end of game 16's line (`deep/v2.*`).

## What it means for the paper

Section 17.6 and 21.3 say the d-Pawn result is a property of Kairos and not of the game, and that finding the reason needs a strong player reading the games. Both change: the reason is a concrete early time-travel attack on f7, often a forced mate, which a strong enough search finds and a weak one doesn't. It is a property of the starting position with a missing d-Pawn, as played by an engine that searches deep enough. Whether perfect play would agree can't be shown, but nothing found points to Kairos's evaluation: the effect survives without the network, with other piece values, and without the mobility terms, a ten times deeper defender can't stop the attack, and the attack also beats ftxi.
