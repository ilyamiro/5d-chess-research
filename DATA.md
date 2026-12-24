# Data manifest and provenance

This document lists every dataset used in the paper, where it is hosted, what is excluded, and the SHA-256 fingerprints of all 18 preregistered plans.

## 1. Preregistered protocol fingerprints (in git)

All `PROTOCOL*.md` files are stored byte-for-byte as written before their games were run or, for `data/holdout`, chosen. The fingerprint of the holdout plan was recorded only in private notes at the time, so its date can't be checked from outside:

| Protocol file | SHA-256 |
|:--|:--|
| `data/odds_main/PROTOCOL.md` | `7231672946c0eada9fbaa5a39448fb1d29a8d9c59ef4ee61a4390b2ac5f790a1` |
| `data/odds_main/PROTOCOL_FTXI.md` | `9c1fe9e81de7d2a6e50be52631768871ee5cbaf036060798787fc922784cf40e` |
| `data/odds_main/PROTOCOL_FTXI_NOTE.md` | `24e1980e04d604130bb1581a600143b0b76290f7e47e9b9e2ebe158b7693a79f` |
| `data/odds_main/PROTOCOL_FTXI_F3.md` | `f5ad07e8c5aef507eb8e98c45797a35764598de77424935c9cda5feea865882c` |
| `data/odds_more/PROTOCOL.md` | `a500804e97e3d2b2888e0d469a288b10ccd1df55f10954477609e274b52a7a88` |
| `data/odds_swap/PROTOCOL.md` | `46b48555bc9712ac12cc46e55fa4beb89f9d74db653bf9ff842e4a0ce9fb0de4` |
| `data/odds_swap/PROTOCOL_SF_S2.md` | `2bd23f2f19e7d8cf71df1696a4adac29da8ad70e577806ec292d9f60b3584ed9` |
| `data/odds_dpawn/PROTOCOL.md` | `dede99b3acdeea7bacbb79b558bbc6c897f0433f3f566dab909a3f2dd6cc752f` |
| `data/odds_dpawn/PROTOCOL_DP.md` | `d28161befc6406d20a498ca274b565d31f4d05974ea493491d33a78f6c697392` |
| `data/holdout/PROTOCOL.md` | `0423078b96cacada5b63d9fc033e05cb916597af77583e486005713bfb1376c8` |
| `data/engine_tests/PROTOCOL.md` | `4504bbb9188f8a80b5161af43c57ad473ca93d759dc67d8d909fa6ffd02a8570` |
| `data/piece_values/PROTOCOL.md` | `ed1eb573378e0ba0ca09c33dab31115712649b5fc058ca4c02b4cbc8c579d90f` |
| `data/why/PROTOCOL.md` | `a158ab5c2c9e3d9e54212a396fa7d2a91220711f596ed2451d70b83a64ce203d` |
| `data/why/PROTOCOL_Z.md` | `7f129b2ed99984e9510f580d7f7cd1ad9bfb8303758192b169fa4320b1b7d99c` |
| `data/odds_main/PROTOCOL_D2.md` | `5fa4ca316b50450035a362c3da73282707b49e73f935f0db992633e4bb4ca1a5` |
| `data/engine_tests/PROTOCOL_V.md` | `5f09884572e06eda51fb3ea098c974d866f503888c297fdb34aedc8c91c3f010` |
| `data/normal_chess/PROTOCOL.md` | `281add2510d5feb8c3b4e37c07e0ee98538477203b8a45bbd2bd6e1adca3312b` |
| `data/normal_chess/PROTOCOL_NS18.md` | `bbad3293a3770ccebd4a2550b9380a60b9013c48afdb217efeee71d4057686fb` |

## 2. GitHub Release `v1.0` archives

Large game logs and feature tables are attached to [Release `v1.0`](https://github.com/ilyamiro/5d-chess-research/releases/tag/v1.0) so `git clone` remains fast (~8 MB) while every experiment stays reproducible.

| Archive | Contents (unpacks into `data/`) | Paper sections | License |
|:--|:--|:--|:--|
| `odds_main_and_more.tar.gz` | `data/odds_pilot/`, `data/odds_main/` (`A`, `B`, `C`, `D`, `F1`, `F2`, `F2b`, `F3`, `book.g.gz`), `data/odds_more/` (`E`, `X`, `K`, `M`, `M2`, `starts.g.gz`, `mid.g.gz`, `mid_positions.jsonl.gz`) | §§17.1–17.5, 17.7–17.9, 18, 19.2 | CC BY 4.0 (author) |
| `odds_swap_dpawn_engine.tar.gz` | `data/odds_swap/` (`S`, `S2`, `SF`, `swap.g.gz`), `data/odds_dpawn/` (`P`, `DC`, `DN`, `DNX`, `DK`, `DX`, `DN100`, `DC100`, `DD`, `dpawn.g.gz`), `data/engine_tests/` (`T0`, `T0h`, `AV`, `AVh`, `even.g.gz`) | §§17.4, 17.6–17.7, 17.10 | CC BY 4.0 (author) |
| `piece_values_run_W.tar.gz` | `data/piece_values/` (`W.jsonl.gz`, `where.g.gz`, `where_candidates.jsonl.gz`, `where_positions.jsonl.gz`) | §§19.3–19.7 | CC BY 4.0 (author) |
| `why_runs_Y_and_Z.tar.gz` | `data/why/` (`Y1`–`Y4`, `why1`–`why4` books and position descriptors, `M_desc`, `W_desc`, `nights/Y1A` & `Y1B`, `Z/ZM1`–`ZM3`, `Z/ZW1`–`ZW3`, `Z/ZY1`–`ZY2`) | §19.3, Appendix B | CC BY 4.0 (author) |
| `normal_chess_D2_and_values.tar.gz` | `data/normal_chess/` (Stockfish runs `N`, `NM`, `NS18` at 100, 1,000 and 10,000 positions, books and position descriptors), `data/odds_main/D2.jsonl.gz`, `data/engine_tests/` (`VR`, `VM`, `VF`, `VK`, `VQ`) | §§17.4, 17.11, 17.12 | CC BY 4.0 (author) |
| `kairos_curated_holdout_features.tar.gz` | `data/curated_research_dataset/` (AI splits & AI manifest only; no human manifest), `data/holdout/` (Kairos holdout splits, `manifest.parquet`, `positions.parquet`), `data/position_features/` (`kairos_positions.parquet`, `kairos_mobility.parquet`, and anonymized numeric `human_positions.parquet`, `human_mobility.parquet`) | §§13–16, 18 | CC BY 4.0 (FirePlank attribution for Kairos games; anonymized derived statistics for human parquets) |

## 3. Public upstream datasets (not duplicated here)

- **Kairos 5D Chess games (full 6.85M-game corpus):** published by Jesse Sissala (FirePlank) on Hugging Face at [`https://huggingface.co/datasets/PlankfullFire/kairos-5d-chess-games`](https://huggingface.co/datasets/PlankfullFire/kairos-5d-chess-games) under **CC BY 4.0** (source engine: [`https://github.com/FirePlank/5d-chess-engine`](https://github.com/FirePlank/5d-chess-engine)). We link to this public dataset rather than re-uploading the raw shards; `scripts/curate_research_dataset.py` and `scripts/holdout_check.py` document exact shard selection, and the curated/holdout subsets used in the paper are provided in Release `v1.0` with CC BY 4.0 attribution.
- **5dc_database:** public GitHub repository [`https://github.com/SuZero-5DChess/5dc_database`](https://github.com/SuZero-5DChess/5dc_database) (commit `8606f67`).

## 4. Explicitly excluded third-party data

The following files from the author's local research workspace are **intentionally excluded** from both git and Release `v1.0`:

1. **Third-party Discord PGN archives and human game files:**
   - `data/discord_downloads/` (`t0.zip`, `2023_5D_Chess_Anniversary_Tourney_Package.zip`)
   - `data/human_corpus/pgn/` (4,134 `.5dpgn` files compiled from Discord archives and community spreadsheets)
   - `data/human_corpus/manifest.csv` and `data/curated_research_dataset/human_verified_manifest.csv` (contain third-party player handles and Discord source filenames)
   - `data/t0database_5dpgn/`, `data/tournament_sheets/`, `data/live_sheets/`, `data/github_sources/`
   - **Reason:** these games and spreadsheets belong to third-party community players and were shared on the 5D Chess Discord without explicit public redistribution licences.
   - **What is provided instead:** `data/position_features/human_positions.parquet` and `data/position_features/human_mobility.parquet` (in Release `v1.0`) contain only derived, anonymized numeric position and mobility counts keyed by opaque game IDs (`hc_XXXX`), with zero move histories, zero PGNs, and zero player names. Git also includes `data/position_features/regression_results.json`, `data/rules_check/human_games_j7.md`, and `data/rules_check/human_j7_j8.txt`.
   - **Impact on script execution:** all engine-game scripts (`odds_main.py`, `odds_more.py`, `odds_swap.py`, `odds_dpawn*.py`, `engine_tests.py`, `piece_values.py`, `why_runs.py`, `holdout_check.py`, `piece_value_table.py`, `table13.py`, `landmark_check.py`, `aggregation_check.py`, and the Kairos paths of `describe_positions.py` and `first_regression.py`) run directly on the Release `v1.0` archives. Scripts that parse raw human `.5dpgn` files or `data/human_corpus/manifest.csv` (`build_human_corpus.py`, `check_archive_unfinished.py`, `human_j7_j8.py`, and the human branches of `extract_positions.py`, `describe_positions.py`, and `first_regression.py`) require obtaining those community PGN archives independently.
2. **Third-party source repositories, reference PDFs, and compiled binaries:**
   - Upstream engine repositories (`repos/`), third-party reference PDFs (`papers/`), community wiki/guide dumps (`literature/`), and compiled shared objects (`data/position_features/phantom_check*.so`, built locally via `scripts/build_phantom_check.sh`).
3. **Unrelated local files:**
   - Unrelated NNUE training recordings (`data/nnue_recs/`), local virtual environments, working drafts, and internal review notes.
