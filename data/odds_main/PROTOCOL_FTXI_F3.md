# Run F3: ftxi with more playouts per move

Written 17 December 2026 at about 23:45, before any game of F3 was played and before any score of F2b was looked at. [`PROTOCOL_FTXI.md`](PROTOCOL_FTXI.md) and [`PROTOCOL_FTXI_NOTE.md`](PROTOCOL_FTXI_NOTE.md) stay as they are, and the main result of the second engine is still F2 and F2b together.

**Why:** ftxi is weak at 1 second per move, and weak play pulls every result towards 50%. I made a faster copy of ftxi ([`../ftxi_fast/`](../ftxi_fast/)) that plays exactly the same moves as the original for the same number of playouts. Built with GCC 16 on my computer, it does about 1.85 times as many playouts per second on one core and about 1.9 times as many with four games at once. GitHub uses g++ 14, and a rougher test with that compiler gives about 1.6 times. At the same 1 second per move it therefore plays like the original would with about 1.6 to 1.9 seconds. F3 is the third step of a strength ladder, after F1 (100 ms) and F2 (1 s).

**Games:** as in F2, with all 23,000 lines, both games of each, at 1,000 ms per move. The only change is the program. GitHub builds it from the patch with g++ 14 and profile-guided optimisation. Before any game, the same job lets the original and the faster copy search the same 101 positions with fixed seeds and compares every move, score and playout count. If anything differs, the job fails and no game is played. Its log also shows how much faster the copy is on GitHub's machines.

**Analysis:** `scripts/odds_main.py report`, unchanged, with the same two tests as F2 (Rooks against Bishops and Rooks against Knights, two-sided, 5%, Holm).

**What I will conclude:** if Rooks cost clearly less than Bishops and Knights at F3, the order found with Kairos holds for a second engine at a better level of play. If the differences stay near zero or Rooks cost more, the order depends on the engine or on the strength of play, and the paper has to say so. Comparing F1, F2 and F3 shows which way the differences move as ftxi gets stronger. F3 alone doesn't replace F2 and F2b as the main result.
