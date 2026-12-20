# Why runs M and W moved apart from Y1 (checks of 19 December 2026)

After run Y, run M's two-timeline positions cost 12.4 Elo more in Y1 than in run M (z +2.1) and run W's 12.2 less than in run W (z −2.9). Together the gap between the runs moved by 24.6 Elo, about 3.4 standard errors. These checks look for anything other than chance. All exploratory, after the results. Scripts are as run (paths point at the session scratchpad, where the per-shard artifacts were downloaded; `Y1A/Y1B.jsonl.gz` here are the two copies of Y1).

| Check | Result |
|---|---|
| Engine binaries (build logs, `sha256sum bins/*`) | W and Y1 to Y4 used the same kairos `0db3b319…` and sprt `8020feb9…`; M and M2 used kairos `25309cc0…` (source differs only by research switches that are off) |
| Settings | Same workflow, nodes 10,000 with ±15% clock jitter per move, EvalBlend 75, no values, no new_env |
| CPU-dependent code (`src/`) | SIMD chosen at compile time (`-C target-cpu=x86-64-v3`), integer network; no runtime dispatch |
| Machines (`het.py`, shards = GitHub machines) | Shard means vary as chance in Y2 (chi2 108 on 103) and Y4 (73 on 79), Y3 slightly more (60 on 39); any machine effect under ~2.5 Elo. Y1's spread is book layout (base and cut lines land on alternate shards) |
| Intervals (`copies.py`, `ab.py`) | The two copies of every Y1 line, played on different machines and hours, agree: M −4.5 (z −0.7), W +2.4 (z +0.5), gap +6.9 (z +0.8). Both copies differ from runs M and W in the same direction |
| State kept between games (`new_game` keeps `known`, `nnue_cache`, `mate_memo`, `travel_memo`, `escapes`) | First action from the same line agrees equally within and across runs: W positions 0.913 (run W), 0.911 (Y1 copies), 0.912 (run W vs Y1); M positions 0.90 everywhere (`first.py`, `first_m.py`) |
| Pairs (`pair.py`) | The two games of a pair (same processes, back to back) agree no more than games on different machines: same result 0.7549 vs 0.7551, identical game 0.1188 vs 0.1181 |
| Identical lines across runs (`overlap.py`) | Mean score differences on shared lines are zero for every pair of runs (|z| < 1.6; W vs Y1 +0.0026, z +0.9). The variance ratio of 1.2 to 1.37 is the (N−1)/N bias of estimating each line's score from its own 4 to 6 games, not dependence |
| Depth and length | Same on both nights for the same positions (M 4.17 plies, 20.0 actions; W 4.36, 20.6) |
| Fresh positions | Y2 under each run's own rule in its own pool gives 70 (M's rule, old pool) and 85 (W's rule, holdout), close to Y1 (68 and 88), not to runs M (55) and W (101) |

Conclusion: nothing differs between the nights except the games themselves. A 3.4-standard-error change happens by chance about once in 1,500 comparisons, and about once in 120 counting the dozen M-against-W comparisons (three groups, the mean and three pieces) among which this one was noticed as the largest. That is unlucky, but every check that could have found another cause came back clean, and two independent new estimates side with Y1.


**Run Z settles it (19 December, evening).** Exact replays of runs M and W (same binaries byte for byte, same books and shards), three each, plus two more Y1 setups, give a gap of 24.5 Elo against 25.6 for the Y1 setup (difference -1.1, -10 to 8), and repeats agree within their intervals (chi2 2.95 on 6). The 3.4-SE move was chance. See `../report_Z.txt` and `../RESULTS.md`.
