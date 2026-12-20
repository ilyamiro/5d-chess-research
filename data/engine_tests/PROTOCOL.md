# Engine tests of Sections 20.1 and 20.4: protocol

Written 18 December 2026, before any counted game was played. The SHA-256 of this file is in NEXT_STEPS.md and in the commit messages of all four runs on the fork's `odds` branch, so a later change would show.

## Questions

1. **Section 20.1, the timeline weight.** Kairos gives a timeline advantage a large weight, 1.3 to 1.9 Queens (paper Section 3.3). Does that weight do any work in play? If Kairos without it plays as well as Kairos with it, the weight is not what makes the engine strong, whatever it says about the value of a timeline.
2. **Section 20.4, summed against averaged material.** Kairos adds up the material on all active boards. Fractal's author expects such an engine to travel in time too often, and the missing pieces in the middle of the game (runs M and M2) say that material over several boards behaves like an average. Does Kairos play better, and does it create fewer timelines, when the material on the active boards is averaged instead?

## Engine

Kairos from the fork's `odds` branch (commit 0456cb5, the program of runs S and S2) with two research switches added in `src/engine/hce.rs` (`data/engine_tests/kairos_switches.patch`). Both are read once from the environment.

- `KAIROS_TL=zero` sets the four timeline-slot weights (`tl_slots`, `tl_slots_heavy`, `tl_slots_threat`, `tl_slots_stm`) to zero.
- `KAIROS_MAT=average` divides the material on the present boards of the active timelines (`MAT_A`) by the number of active timelines. Material on inactive timelines (`MAT_I`) stays added up.
- Unset, the engine is unchanged. Any other value stops the engine with a panic, so a typing error can't pass silently.

NEW is Kairos with one switch set, BASE is Kairos without it, and both are the same binary. They play each other at 10,000 positions per move, with the evaluation blend at 75 (the engine as it plays, 75% network) or at 0 (the hand-written evaluation only, where the weights live).

| Run | Switch of NEW | EvalBlend |
|:--|:--|:--:|
| T0 | `KAIROS_TL=zero` | 75 |
| T0h | `KAIROS_TL=zero` | 0 |
| AV | `KAIROS_MAT=average` | 75 |
| AVh | `KAIROS_MAT=average` | 0 |

## Games

The book is `data/engine_tests/even.g.gz` (copied to `odds/even.g.gz` on the fork): 2,000 different openings of four actions with all pieces, whose two evaluations average within 50 of even, taken in order from the pools of the first experiment. It contains all 1,000 full-set openings of the earlier books. Each opening is played twice, once with NEW as White and once as Black, so each run has 4,000 games, in 10 shards on GitHub. A shard starts no new pair after 5 h 20 min, and I report how many games were played.

## Analysis (`scripts/engine_tests.py`)

Games that end in a protocol error (an engine not answering, an illegal action, no move although it has legal moves) are left out and counted. If they are more than 1% of a run, I also count each of them as a loss for the side that caused it and report whether the conclusions change.

- **Main tests.** `report`: NEW's score against BASE, as Elo with a 95% interval, standard errors clustered by opening, two-sided at 5%. For question 1, T0 and T0h, with Holm's correction over the two. For question 2, AV and AVh, with Holm's correction over the two.
- **Secondary test for question 2.** `timelines`: the number of timelines each side creates per game, found by replaying every game with the rules engine ftxi, NEW minus BASE, clustered by opening, two-sided at 5%, in AV and AVh with Holm's correction over the two.
- **Exploratory, and called that.** The timelines created in T0 and T0h, and in all four runs the share of actions that create a timeline when the mover's own score is at least 100 ahead, level, or at least 100 behind.

## What I will conclude

**Question 1:**
- NEW worse at a blend: the timeline weight does work in play at that blend.
- Not different from zero: no effect could be found at this strength, and I give the interval as the size it can't exceed.
- NEW better: the weight hurts Kairos at that blend.

**Question 2:**
- Main tests: averaged material plays better, the same, or worse than summed material, read as above.
- Secondary: fewer timelines for NEW support Fractal's expectation that summing makes an engine travel more; no difference or more timelines go against it.

## Limits written down before the games

- At blend 75 the network makes up 75% of the evaluation and has its own idea of material and timelines, which the switches don't touch. A null result there is weak evidence.
- At blend 0 the residual network of the hand-written evaluation is still on, and it reads the slot counts, so `KAIROS_TL=zero` doesn't remove every timeline term.
- Averaging covers the active boards only.
- One strength, and an engine against itself.

## What was played before this file

To test the switches and the scripts I played smoke tests on my own computer at blend 0 and 10,000 positions on 20 openings of the book: 40 games of T0h, and tests of AVh and T0 that I stopped early, when AVh had finished 6 games and T0 none. While testing `report` I saw the scores of the 46 finished games. T0h was 20 wins and 20 losses, AVh 5 wins and 1 loss. None of these games are counted.
