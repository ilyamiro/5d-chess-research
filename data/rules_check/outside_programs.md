# The rules check against two outside programs (19 December 2026)

The same 5,651 positions as `j7_j8.txt` (150 random Turn Zero games of 40 actions that prefer time travel, `random_positions.g.gz`) were replayed in two rule implementations written independently of Kairos and ftxi, and their full move lists (every move of every piece on every board the player can move on, before any check filter) were compared with Kairos's (`ktools rules 0 nomate`, 987,461 moves).

- **5d-chess-js 1.2.1** (Shaun Wu and contributors, npm, published 2021-12-15, AGPL-3.0; gitlab.com/5d-chess/5d-chess-js), variant `turn_zero`, `moves('object', false, false)` with detection off. It accepted every move of the 150 games and lists exactly the same moves as Kairos in all 5,651 positions (0 differences).
- **5dcol** (ForkKILLET, github.com/ForkKILLET/5dcol, commit 58448ba of 2026-12-17, MIT), `packages/core` `Multiverse.getMoveTargets`, run with Node 24's `--experimental-transform-types`. It differs from Kairos in 23 positions, 24 moves, none of them a move to another board and none about J7 or J8:
  - 12 castlings Kairos lists and 5dcol doesn't, and 2 King moves to g1 that 5dcol lists from d1 and e2. All are on boards where one side has two Kings (the second came through time travel). 5dcol keeps one castling flag per side and board, clears it when any King of that colour moves, and gives castling targets to every King of that colour; Kairos uses each piece's own unmoved mark, as 5DFEN does.
  - 10 en passant captures 5dcol lists and Kairos doesn't. In each the opposing pawn had moved one square, while another pawn of that colour stood two squares behind it; 5dcol's test doesn't check that the square it came from is now empty, so these are false.

So both outside programs agree with Kairos on the two rules the paper relies on (a sliding piece is blocked by its own earlier copy, J7; a sliding piece can't cross a missing board while a Knight can, J8) and on every move between boards.

Reproduce: `scripts/rules_outside/replay_5d_chess_js.js` and `replay_5dcol.ts` print each program's moves for the `G` lines of the Kairos dump, and `compare_moves.py <dump> <moves>` compares them. Output:

```
5d-chess-js
positions compared 5651 with any difference 0
moves: kairos 987461 js 987461

5dcol
positions compared 5651 with any difference 23
moves: kairos 987461 js 987461
12 ('kairos only', 'K', 'same board') [(686, '0,15,4,7>0,15,6,7'), (688, '0,16,4,7>0,16,6,7'), (690, '0,17,4,7>0,17,6,7')]
10 ('js only', 'P', 'same board') [(107, '-2,14,2,2>-2,14,3,3'), (107, '-2,14,4,2>-2,14,3,3'), (1382, '0,19,3,4>0,19,2,3')]
2 ('js only', 'K', 'same board') [(719, '1,14,4,1>1,14,6,0'), (5504, '1,18,3,0>1,18,6,0')]
```
