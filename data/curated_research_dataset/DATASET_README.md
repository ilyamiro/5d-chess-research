# Curated 5D Chess Research Dataset

This directory contains the unified, verified, analysis-ready dataset assembled for the research paper *Geometry vs. Reality in Multiverse Chess: Analytical Mobility Bounds and Empirical Piece Valuation in 5D Chess with Multiverse Time Travel*.

## 1. Corpus inventory

| Split / file | Games | Unique openings | Variants | Purpose |
|---|---:|---:|---|---|
| `human_verified_manifest.csv` (`data/human_corpus/pgn/`, excluded from public release; see `DATA.md`) | **3,997** `ftxi`-verified (2,692 decisive/drawn; 1,166 classical clocked) | — | 3,941 Turn Zero, 30 Defended Pawn, 16 Princess (TZ), 4 Reversed Royalty, 3 Two Timelines, 3 Custom | Primary human empirical benchmark (`community`: 855 multi-player games; `mauer01_archive`: 3,142 Turn Zero games) |
| [kairos_peak_curated.jsonl.gz](kairos_peak_curated.jsonl.gz) (10.3 MB) | **25,000** | 979 (top-10 share: 1.1%) | Turn Zero | Highest-strength balanced peak-generation Kairos (Dec 13–16, mean depth **9.11**, `|ΔElo| ≤ 8`), stratified across all 5 timeline regimes (`L=1`: 2,304; `L=2`: 4,000; `L=3–4`: 7,505; `L=5–7`: 8,004; `L≥8`: 3,187) |
| [kairos_variants_and_fairy.jsonl.gz](kairos_variants_and_fairy.jsonl.gz) (8.4 MB) | **18,233** | 4,697 | **2,421 Fairy - Global** (U, D, Pr, Br, CK, RQ), **4,812 Fairy - Royal Queen & Common King**, 4,000 Reversed Royalty, 3,000 Two Timelines, 2,000 Reversed White, 2,000 Default | Empirical valuation of fairy pieces (Unicorn, Dragon, Princess, Brawn, Common King, Royal Queen) and cross-variant robustness |
| [kairos_era_ladder.jsonl.gz](kairos_era_ladder.jsonl.gz) (6.7 MB) | **16,000** (4,000 × 4 eras) | 1,059 (top-10 share: 2.3%) | Turn Zero | Circularity & convergence benchmark across 4 Kairos generations (Oct early HCE → Oct HCE+EvalNet → Dec mid-NNUE → Dec peak depth-9.53 NNUE+HCE) |
| [kairos_ablations.jsonl.gz](kairos_ablations.jsonl.gz) (4.8 MB) | **11,939** | 1,096 (top-10 share: 2.8%) | Turn Zero | Causal natural experiments from 12 Kairos eval-ablation SPRTs (`abl2_piece`, `abl2_pawn`, `abl2_psqt`, `abl_ch_mob`, `abl_ch_piece`, `abl_ch_king`, `abl_ch_threat`, `values_5d`, `hce_kingless`, `piece_value_lone`, `piece_value_lone2`, `xs_jur`) |

- **Globally unique curated AI games across all 4 splits:** **67,225** (71,172 split rows; overlap occurs only between `kairos_peak_curated` and the Era 4 slice of `kairos_era_ladder` and is uniquely keyed by `game_hash` in [curated_ai_manifest.parquet](curated_ai_manifest.parquet)).
- **Verification:** Replaying 200 stratified games across all four AI splits (including 50 `Fairy - Global` games) through `repos/5d-chess-engine/target/release/ktools evalpos` passed **200/200 (100.0%)** with exit code 0 and zero errors (using the `promo` bitmask field in each JSON record). All 3,997 human games passed `ftxi` (`engine.game.from_pgn`) replay verification.

## 2. Quality audit of raw Kairos pool (616,444 games across 75 SPRT shards)

From the full 927-shard, 6,853,649-game Hugging Face release (`index.csv`, 15 Oct – 16 Dec 2026), we downloaded 75 strategic shards (209.3 MB compressed, 616,444 raw games) spanning all four engine generations plus eval-ablation runs:

| Raw era stratum | Shards | Raw games | Clean terminal | Engine faults | Mean depth | Mean engine actions | White win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| `era1_early_hce` (Oct 15–17) | 7 | 86,040 | 85,992 | 1 | n/a | 29.0 | 50.3% |
| `era2_hce_evalnet` (Oct 21–30) | 10 | 177,130 | 176,699 | 51 | 6.40 | 46.4 | 53.8% |
| `era3_nnue_mid` (Dec 1–11) | 9 | 59,068 | 58,967 | 15 | 6.49 | 42.6 | 53.5% |
| `peak_balanced` (Dec 13–16) | 35 | 187,018 | 186,484 | **0** | **8.45** | **50.8** | 54.6% |
| `ablation_or_5d_exp` | 14 | 107,188 | 106,999 | 16 | 7.77 | 45.4 | 53.8% |

Key data-hygiene findings motivating curation ([curate_research_dataset.py](../../scripts/curate_research_dataset.py)):
1. **Heavy cross-shard duplication:** 139,956 out of 586,699 clean eligible records (**23.9%**) were exact `(position, moves)` duplicates across/within shards and were removed globally before selection.
2. **Strength jump across eras:** Early Oct 15 HCE games average only 29 engine actions; by Dec 13–16 (`peak_balanced`), zero engine faults occur across 187,018 games, mean search depth reaches 8.45 (curated: **9.11**), and games average 50.8 engine actions.
3. **Research-utility selection score $U(g) \in [0, 100]$:** Combines search depth & PV reliability (`u_depth` [0–25]), opening competitiveness `|eval[0]|` (`u_balance` [0–20]), 5D multiverse richness (`n_timelines`, `n_time_travels`, `n_multi_board_actions`, `u_multiverse` [0–20]), tactical/material tension (`eval_std` & `eval_sign_flips` on fixed-player view, `u_tension` [0–15]), substantive middle/endgame length (`u_length` [0–10]), and opponent Elo parity (`u_parity` [0–10]). Combined with per-opening capping and 5-bin timeline-regime stratification, top-10 opening share drops to **1.1%** in `kairos_peak_curated`.

## 3. Kairos source-code audit (`repos/5d-chess-engine`) and research implications

Inspecting `FirePlank/5d-chess-engine` (`src/engine/{hce,nnue,ab,uci}.rs`, `src/bin/{sprt,tune,ktools}.rs`, and `docs/design/{teacher_games_plan,timelines_and_chess,king_aware_nnue}.md`) reveals four findings that directly shape our empirical methodology:

1. **Independent engine confirmation of our Stage 1 analytical predictions:** In `src/engine/hce.rs` (`tuned_weights()`), Texel tuning on Kairos games produces active-timeline material weights `Pawn = 484.2 (1.00)`, `Knight = 845.5 (1.75)`, **`Rook = 944.9 (1.95)`**, **`Bishop = 1553.5 (3.21)`**, `Queen = 2464.5 (5.09)` — reproducing the Bishop-over-Rook reversal (`B/R = 1.64`) and Rook collapse toward Knight predicted by our own-past self-blocking and dynamic parity theorems. Inactive-timeline material decays to 26–45% of active values (`mat_i_knight = 219.3`, `mat_i_rook = 316.4`, `mat_i_bishop = 630.7`, `mat_i_queen = 1097.3`, `mat_i_pawn = -83.8`), and `tl_slots = 2332.7` (per slot; one timeline of lead changes the slot difference by 2, so ~1.26–1.89 Queens).
2. **Regime-dependent valuation (`L = 1` vs. `L ≥ 3`):** In `docs/design/timelines_and_chess.md`, FirePlank documents that applying 5D-tuned weights (`R ≈ 945, B ≈ 1554`) to single-timeline (`L = 1`) play severely undervalued the Rook, forcing Kairos to add a separate 2D-chess feature block fitted to Peras that fades out completely beyond `CHESS_MAX_LINES = 1` (`fade1 = 1.0`, `fade2..8 = 0.0`). Our timeline-stratified `kairos_peak_curated` split (`L=1` through `L≥8`) directly enables estimating this regime shift quantitatively.
3. **Eval-circularity and fairy-piece caveat:** In `hce.rs`, standard piece weights were Texel-tuned, whereas fairy piece weights (`mat_a_brawn = 150.0`, `mat_a_unicorn = 250.0`, `mat_a_dragon = 150.0`, `mat_a_princess = 899.8`) remain frozen at hand-picked defaults (and `kairos.nnue` learns from game outcomes + search scores across 6 board roles: mandatory, optional, opponent, inactive, past 1–2, past 3–4, plus dense HCE bridge features). Therefore:
   - Standard piece valuations on Kairos self-play must be cross-checked across our **4-era ladder** (`kairos_era_ladder`) and against **human games** (`human_verified_manifest.csv`) to separate genuine game-theoretic values from HCE/NNUE prior circularity.
   - Fairy piece valuations from `Fairy - Global` (2,421 games) should be cross-validated against **heuristic-free `ftxi` MCTS** and **material-odds causal matches**.
4. **Direct reuse of Kairos tools in Phases 3–5:**
   - `sprt` supports `--book`, `--unpaired`, `--nodes`/`--depth`/`--tc`/`--tc-new` (8× teacher time-odds), and `--new-option`/`--base-option` (with UCI `EvalBlend=0` for pure HCE and `OwnBook=false`), allowing us to run both **color-swapped material-odds causal experiments** (removing one piece from Turn Zero or Global start positions) and our **6-baseline pentanomial GSPRT Elo tournament** directly at Rust speed.
   - `ktools` (`evalpos`, `nnuedata`, `tlcorpus`, `futurestats`, `matescan`, `depthstat`) and `tune` natively ingest our curated `.jsonl.gz` schema (using `G <promo> <position> moves <moves>`).

## 4. Attribution

- **Kairos games & engine:** Credit per CC BY 4.0: *Kairos 5D Chess games, by FirePlank (https://github.com/FirePlank/5d-chess-engine), https://huggingface.co/datasets/PlankfullFire/kairos-5d-chess-games*.
- **Human games:** `SuZero-5DChess/5dc_database`, `mauer01` Turn Zero archive (`t0.zip`), live community *5D Chess Games Database* Google Sheet, 5D Chess League Seasons 2–5, Pogchamps S4, and *5D Chess Lab* public human games.
