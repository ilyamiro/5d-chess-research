# Table 14 on Kairos games I haven't used: protocol

Written 18 December 2026, before any of these games was selected, replayed or fitted. The SHA-256 of this file is recorded in `NEXT_STEPS.md` the same day, before the fit is run.

## Why

Weak point 4 of `NEXT_STEPS.md`. I planned the fit on positions with one timeline only as a check, and it became the main regression result (Table 14) after I had seen that the model with all positions fails. Its p-values are therefore too optimistic. The fix is to run that exact model once on games it has never seen, with the tests fixed in advance.

## Games

- Source: the same 75 published Kairos matches (`data/hf_kairos_games/selected_shards.json`), read by the same code (`curate_research_dataset.process_shard`), with the same removal of duplicates.
- Every game whose hash is in `curated_ai_manifest.parquet` (all 67,225 games used so far, in any part) is removed first, so no game is used twice.
- The selection rules that made the games of Table 14 are then applied unchanged to what is left: the 25,000 strongest games (`peak_balanced`, the same filters, spread over timeline groups, at most 28 per opening), 4,000 from each of the four stages (at most 12 per opening), and up to 1,000 from each of the twelve experiments with a part of the evaluation switched off (at most 10 per opening). The other variants are not needed, since Table 14 uses only the standard variant.
- The rules pick games by a quality score. With the best games already used, the new ones rank lower on that score, for example a slightly smaller search depth. This is the one way in which the new games differ by design, and I will report the mean depth of both sets.
- They are new games of the same engine versions and the same opening pools. So this repeats Table 14 on new games from the same population, not on a different engine or different openings.

## Model

Exactly Table 14 (`regression_checks.py`, `allTZ_L1`): standard Turn Zero games, positions with one active timeline, the usual filter (no check, no capture on the next action), the same controls, positions weighted 1/(kept positions of the game), standard errors clustered by opening, Fieller intervals for ratios. Positions are made by `extract_positions.walk`, the code that made Table 14's positions. As a check of my code path, the same fit on the old games has to reproduce Table 14 (47,681 games, Rook 0.51 of a Bishop) before the new games are fitted.

## Tests

- **Main tests:** (1) Rook minus Bishop, β_R − β_B; (2) Rook minus Knight, β_R − β_N. Two-sided, 5%, Holm's correction over the two.
- **Planned comparison:** each of the five piece coefficients and the ratios to the Bishop, new minus old, from one fit of both sets together with separate coefficients, clustered by opening, since the two sets share openings. Reported with Holm over the five coefficients.
- Exploratory, and called that: the same by part (strongest games, stages, experiments), and the Pawn as the unit.

## What I will conclude

- Both main tests negative: the order Rook below Bishop and below Knight on one timeline holds on new games, so it doesn't depend on having chosen that model after seeing the first data. The paper says so in Sections 16.2 and 19, and the p-values of Table 14 can be read as they are.
- Rook minus Bishop negative but Rook minus Knight not: the regression supports only the first, as weak point 6 already suspected, and the Rook below the Knight rests on the games with a missing piece and run S.
- Neither negative: Table 14's order was partly luck of the first sample, and the paper has to say so.
- A clear difference in the planned comparison: the size of the values depends on the sample, which I would report along with whether the lower quality score of the new games could explain it.
