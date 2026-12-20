# J7 and J8 in the human games (20 December 2026)

The user has no client access, so instead of a test in the Steam client I checked whether real human games ever contain a move that J7 or J8 forbids. Script: `scripts/human_j7_j8.py data/human_corpus/pgn`, output `human_j7_j8.txt`. It replays every human record (`data/human_corpus/pgn`, all 4,134, including the 137 ftxi could not read) with `scripts/replay5d.py`. It skips 58 records in other variants and 119 that use short notation, and 47 stop partway because the replayer couldn't apply a move.

**Sliding moves to another board.** There are 6,889 Rook, Bishop, Queen and Princess moves to another board in 3,957 games. Walking the path of each one finds no move that passes another piece, passes its own earlier copy, or crosses a missing board.

**Chances (J7).** Before every half-action, I counted each own Rook, Queen or Princess on a playable board.
- When the square one turn earlier is free or holds an enemy piece, J7 allows a straight move back in time. That happened 27,910 times, and players took it 764 times (2.7%).
- When its own earlier copy stands there, J7 forbids the move. If the past copy didn't block, as the 2022 Steam guide by Mad Dog Mcnulty claims, it could still reach a free or enemy square further back. That happened 40,813 times, and players took it 0 times. At the same rate we'd expect about 1,100.

By group:
- Community databases: 11,062 chances, 0 taken.
- Tournaments, leagues and championships: 2,896 chances, 0 taken (about 75 expected).
- mauer01's archive: 26,855 chances, 0 taken.

**Limits.**
- (1) The community database says its games were "audited with" ftxi, which plays J7, so a game breaking J7 could have been left out there. mauer01's archive came raw from Discord (`data/discord_downloads/t0.zip`), and every record of it was checked, so it has no such filter. It is mostly 2022 (2,872 of 3,248 games), before FirePlank's web app (2026).
- (2) No record names the program it was played in. The official client is the likely source, but a web version built on 5d-chess-js, which also plays J7, can't be ruled out from the records.
- (3) J8 has no chance count. There were 0 moves across a missing board, but I didn't count how often such a move was possible.

**Side finding.** 5d-chess-js 1.2.1 can't import any human record with a move to the turn-0 board, though Kairos plays such moves (1,284 of the 10,000 DC games) and Tones's guide says Black can travel to the first turn in Turn Zero. 56 human records fail on it. After importing such a record, 5d-chess-js's own move list also stops one turn short of turn 0 (for example, a Bishop on (0T6)f8 is offered (0T1)f3 but not (0T0)f2). In the earlier rules check its move lists matched Kairos's exactly, so the cause is probably how it numbers the boards of an imported Turn Zero record. Why it happens is still open, and it doesn't touch J7 or J8.

**Client check.** On 20 December the user confirmed in the official client that both J7 and J8 hold.
