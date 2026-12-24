# How much is a piece worth when it can travel in time?

Analytical mobility formulas, corpus measurements, and controlled self-play experiments estimating piece values in *5D Chess with Multiverse Time Travel*.

Author: Illia Miroshnichenko (`ilyamiro.work@gmail.com`)

## Papers

- **12-page LNCS version** (prepared for *Advances in Computer Games 2027*): [`paper_lncs/paper_lncs.pdf`](paper_lncs/paper_lncs.pdf) (LaTeX source: [`paper_lncs/paper_lncs.tex`](paper_lncs/paper_lncs.tex)).
- **Full paper**: [`paper_draft.md`](paper_draft.md) (Word build: [`paper_draft.docx`](paper_draft.docx)).

## Summary of results

1. **Exact empty-board geometry.** Exact closed-form mobility formulas for every piece on rectangular boxes, staircases, and arbitrary multiverse polycubes (`src/analytics/`), verified to $10^{-11}$ against brute-force enumeration (`tests/test_analytics.py`, 34 tests). Because a stationary Rook's own copy stands one turn behind it, it loses the straight-backward turn ray and has fewer moves than a Knight on every balanced box of 2 to 13 equally long timelines of at least three turns.
2. **Real-board mobility.** Across 3,967 human games and 64,225 games of the engine Kairos (4.1 million positions), a Rook keeps 13% of its empty-board moves in human games (2.9 moves on average), against 60% for a Knight (7.1), 6.4 for a Bishop, and 18.3 for a Queen. The Rook stood still on the previous turn 95% of the time, and its own past copies account for roughly 40% of its lost moves.
3. **Controlled piece-removal experiments (about 1.3 million engine games, not counting run Z, which only replayed earlier ones).** With one piece removed at the start (runs A–D, E, X, K, F1–F3) or swapped into a balanced start (runs S, S2, SF), a Rook is worth 0.56 of a Bishop at Kairos's main budget (10,000 positions per move) and stays below the Bishop across budgets, without the neural network, when Kairos is given equal or normal-chess piece values, and for a second engine (`ftxi`, MCTS with no piece values). The same experiments in normal chess (runs N, NM, NS, about 310,000 games of Stockfish) put the Rook above the Bishop, so the method itself doesn't make Rooks cheap. On the normal-chess scale with a Bishop at 3, level B gives roughly 1.7 for a Rook, 2.8 for a Knight, and 10.5 for a Queen.
4. **Multi-timeline dilution and board/square effects.** Removing pieces in the middle of real games (runs M, M2, W, Y, Z) shows that a piece on one of $n$ active timelines costs less than a piece on a single board. On average scores the share is 0.51 with two timelines and 0.28 with three or more, close to $1/n$, but this depends on the scale. With a starting advantage for every position it is 0.64 to 0.84 and 0.48 to 0.68 (exploratory, `scripts/starting_advantage.py`). A piece on a board that its owner must move on costs about twice as much as one on a board that its owner only may move on, and a central piece costs 53 Elo more than a rim piece.
5. **File-dependent Pawns.** Removing the d-Pawn gains 120 Elo at level B (and 219 Elo at 1,000,000 positions per move), largely because the open d-file and c1–h6 diagonal allow an early time-travel attack on f7 that is often a forced mate, ruling out the Pawn as a single unit of value.

## Repository layout

```text
paper_lncs/                 12-page LNCS LaTeX source and compiled PDF
paper_draft.md              Full paper (source of truth) and paper_draft.docx
figures/                    All 15 figures referenced in the full and LNCS papers
src/analytics/              Exact 4D mobility, self-blocking, and parity formulas
tests/test_analytics.py     34 brute-force verification tests for src/analytics/
scripts/                    Analysis, replay, regression, odds, and figure scripts
data/
  */PROTOCOL*.md            Preregistered experiment plans (unchanged; SHA-256 listed in DATA.md)
  */RESULTS*.md             Experiment result summaries
  */report_*.txt            Saved script reports matching the tables in both papers
  */compare_*.txt           Saved cross-run comparison outputs
  engine_tests/             Kairos evaluation-switch patches and reports
  normal_chess/             The same experiments in normal chess with Stockfish
  ftxi_fast/                ftxi speed patches, equivalence checker, and benchmarks
  odds_dpawn/deep/          Deep-search mate verification inputs and PV logs
  piece_values/             Run W Rust book builder (odds_where.rs), reports, and summary tables
  position_features/        Saved regression_results.json, table13.txt, aggregation/landmark checks
  rules_check/              Cross-engine move-generation verification logs and test games
  why/                      Runs Y/Z Rust book builder (odds_why.rs), reports, and night-effect checks
```

## Data availability and exclusions

See [`DATA.md`](DATA.md) for the complete inventory, schemas, and SHA-256 fingerprints of all 18 preregistered plans.

- **Included directly in git:** all preregistered protocols, saved statistical reports, summary JSON/CSV outputs, rules-verification logs, engine patches, Rust book builders, and deep-search mate outputs.
- **Included in GitHub Release `v1.0`:** all raw game logs (`.jsonl.gz`), opening books (`.g.gz`), position descriptors, curated Kairos splits, and extracted position/mobility feature tables (`.parquet`), split into modular `.tar.gz` archives (~1.0 GB total) with `SHA256SUMS.txt`. See [`releases/tag/v1.0`](https://github.com/ilyamiro/5d-chess-research/releases/tag/v1.0).
- **Public Hugging Face dataset (not duplicated here):** the raw Kairos self-play corpus stays at its public upstream location, [*Kairos 5D Chess games*](https://huggingface.co/datasets/PlankfullFire/kairos-5d-chess-games) by Jesse Sissala (FirePlank, [`FirePlank/5d-chess-engine`](https://github.com/FirePlank/5d-chess-engine)), licensed under CC BY 4.0. The curated and holdout Kairos subsets in Release `v1.0` are derived from that dataset under CC BY 4.0 with attribution.
- **Excluded third-party Discord PGNs:** raw human `.5dpgn` game archives obtained from the 5D Chess Discord and community spreadsheets (including `mauer01`'s personal Turn Zero archive `t0.zip`, the 2023 Anniversary Tournament package, `data/human_corpus/pgn/`, `data/human_corpus/manifest.csv`, tournament signup/pairing spreadsheets, and community database exports) are **excluded from both this repository and Release `v1.0`**, because they contain third-party player games and usernames shared on Discord without explicit public redistribution licences. To keep the human-game analyses inspectable without redistributing third-party PGNs or player identifiers, Release `v1.0` includes only the derived, anonymized numeric feature tables (`human_positions.parquet` and `human_mobility.parquet`, containing piece and mobility counts keyed by opaque IDs, with no moves or player names), and git includes `data/rules_check/human_games_j7.md`, `data/rules_check/human_j7_j8.txt`, and `data/position_features/regression_results.json`. Re-running `scripts/extract_positions.py`, `scripts/check_archive_unfinished.py`, `scripts/human_j7_j8.py`, or the human-corpus sections of `scripts/describe_positions.py` and `scripts/first_regression.py` from raw games requires obtaining the community PGN archives directly.

## Quick start

### 1. Environment

With Nix:

```bash
nix-shell shell.nix
```

Without Nix (Python 3.10+):

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Verify analytical formulas (no data download needed)

```bash
pytest tests/test_analytics.py
```

All 34 tests check the closed-form mobility, self-blocking, and parity formulas against brute-force move enumeration.

The same formulas are also proved for all parameter values in Lean 4 ([`lean/`](lean/README.md), no external dependencies, no `sorry`, only Lean's standard axioms):

```bash
cd lean && nix-shell -p lean4 --run "lake build"
```

### 3. Download experiment data from Release `v1.0`

Download the desired `.tar.gz` bundles (or all six) and `SHA256SUMS.txt` from [Release `v1.0`](https://github.com/ilyamiro/5d-chess-research/releases/tag/v1.0), verify checksums, and unpack from the repository root:

```bash
sha256sum -c SHA256SUMS.txt
for f in *.tar.gz; do tar -xzf "$f"; done
```

Each archive unpacks cleanly into its matching `data/<experiment>/` folder.

### 4. Re-run key analysis scripts

See Appendix C of [`paper_draft.md`](paper_draft.md) for the full script-to-section mapping. Examples after unpacking Release `v1.0`:

```bash
python3 scripts/odds_main.py report data/odds_main/B.jsonl.gz
python3 scripts/odds_more.py mid data/odds_more data/odds_more/M.jsonl.gz
python3 scripts/odds_swap.py report data/odds_swap/S.jsonl.gz
python3 scripts/odds_dpawn2.py report data/odds_dpawn
python3 scripts/odds_dpawn_attack_share.py data/odds_dpawn/DD.jsonl.gz 100
python3 scripts/piece_values.py report data/piece_values data/piece_values/W.jsonl.gz
python3 scripts/why_runs.py report data/why
python3 scripts/why_runs.py replay data/why
python3 scripts/engine_tests.py report data/engine_tests
python3 scripts/normal_chess.py report start data/normal_chess/N_100.jsonl.gz
python3 scripts/level_ratio.py data/odds_main/B.jsonl.gz -- data/odds_main/D.jsonl.gz data/odds_main/D2.jsonl.gz
python3 scripts/holdout_check.py fit
python3 scripts/piece_value_table.py
```

### 5. Rebuild papers

- **LNCS PDF** (requires `pdflatex` with `llncs`, `booktabs`, `caption`, `float`):
  ```bash
  cd paper_lncs && pdflatex paper_lncs.tex && pdflatex paper_lncs.tex
  ```
- **Full paper `.docx`**:
  ```bash
  python3 scripts/build_paper_docx.py
  ```

## External software and commits

- **Kairos (`5d-chess-engine`)**: Jesse Sissala (FirePlank), [`FirePlank/5d-chess-engine`](https://github.com/FirePlank/5d-chess-engine), commit `dc02a64`. The odds-game runner and GitHub Actions workflows used to generate the controlled self-play datasets are on the `odds` branch of [`ilyamiro/5d-chess-engine`](https://github.com/ilyamiro/5d-chess-engine/tree/odds).
- **ftxi (`5dchess_engine`)**: [`ftxi/5dchess_engine`](https://github.com/ftxi/5dchess_engine), commit `664277d` (speed patches used for run F3 in `data/ftxi_fast/`).
- **Fractal**: [`Silicon-Spider/Fractal`](https://github.com/Silicon-Spider/Fractal), commit `fa46067`.
- **5d-chess-js**: [`5d-chess/5d-chess-js`](https://gitlab.com/5d-chess/5d-chess-js), version `1.2.1`.
- **5dcol**: [`ForkKILLET/5dcol`](https://github.com/ForkKILLET/5dcol), commit `58448ba`.
- **5dc_database**: [`SuZero-5DChess/5dc_database`](https://github.com/SuZero-5DChess/5dc_database), commit `8606f67`.

## License and citation

- Original code (`src/`, `scripts/`, `tests/`, patches, Rust book builders): **MIT License**.
- Manuscripts, figures, protocols, reports, and author-generated experiment data: **CC BY 4.0**.
- Derived Kairos dataset subsets (`curated_research_dataset`, `holdout`): **CC BY 4.0**, attributed to Jesse Sissala (FirePlank).

See [`LICENSE`](LICENSE) and [`CITATION.cff`](CITATION.cff) for details.
