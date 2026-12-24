# The same experiments in normal chess: results

24 December 2026. Plans: [`PROTOCOL.md`](PROTOCOL.md) and [`PROTOCOL_NS18.md`](PROTOCOL_NS18.md) (NS moved to Stockfish 18). Every number is in `report_<run>_<positions per move>.txt`. Paper: Section 17.11.

| Run | Main level | Rook minus Bishop | Rook minus Knight | Rook in Bishops |
|:--|:--:|:--:|:--:|:--:|
| N, missing from the start | 100 | +88 Elo (61 to 114) | +140 (115 to 165) | 1.17 (1.12 to 1.23) |
| NM, taken in the middle of the game | 100 | +115 (76 to 153) | +167 (129 to 205) | 1.24 (1.15 to 1.33) |
| NS18, one against the other in one game | 10,000 | +270 (263 to 276) | +444 (435 to 453) | |

- All six main tests pass, with the opposite sign to 5D Chess. The method doesn't make Rooks cheap.
- The sizes are squeezed because the scores are near 0% (a Queen is only 1.5 to 1.8 Bishops). At 10,000 positions N and NM are too close to 0% to compare pieces.
- The two games were played by two engines, so not all of the difference has to belong to the games.
- The files `NS_*.jsonl.gz` are the first try with Stockfish 19, which refuses the swapped positions. Only their control games were played, and nothing uses them.
