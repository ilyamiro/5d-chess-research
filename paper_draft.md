---
title: "How much is a piece worth when it can travel in time?"
subtitle: "Geometry and real games in 5D Chess with Multiverse Time Travel"
author: "Illia Miroshnichenko"
date: "December 2026"
---

# Abstract

In normal chess everyone roughly agrees that a Knight is worth 3 Pawns, a Rook 5 and a Queen 9. In 5D Chess with Multiverse Time Travel, where a piece can also move to the past or to another timeline, neither players nor engines agree. I count how many moves every piece has on empty boards and derive exact formulas for multiverses of any shape. A Rook that stayed on its square blocks its own way back in time, so with 2 to 13 equally long timelines of at least three turns it always has fewer moves than a Knight. On the real boards of 3,911 human games a Rook keeps only 13% of its empty-board moves and a Knight 60%.

To find out what the pieces are worth, I let engines play about 1.3 million games, not counting one run that only replayed earlier ones, most of them with one piece missing that nobody chose to lose. For the engine Kairos a missing Rook costs 0.56 of a missing Bishop and less than a missing Knight. The Rook stays below the Bishop when Kairos is given equal piece values or those of normal chess, and for a second engine, ftxi, that uses no piece values. The Rook below the Knight holds only for Kairos. When a piece is taken from one of several boards in the middle of a game, it costs less the more timelines there are, although how fast its weight falls depends on how it is measured. A side without its d-Pawn even plays better, largely because the open lines allow an early attack through time. In normal chess the same experiments, about 310,000 games of Stockfish, give the usual order, with a Rook worth more than a Bishop, so the way I measure isn't what makes the Rook cheap. The main limit is that most results come from one engine.

# 1. Introduction

## 1.1 The problem

When I play normal chess, I use piece values all the time without thinking about where they come from. If I can trade my Knight for a Rook, I do it, because 5 is more than 3. Those numbers are old, they were argued about for more than two centuries, and today they are backed up by millions of games and by engines that play better than any human. They aren't laws of the game, but they work well enough that a beginner can learn them in a minute.

5D Chess with Multiverse Time Travel (Thunkspace, 2020) takes that away. The pieces look the same and the board is still 8 by 8, but every move creates a new board, the old boards stay where they were, and a piece can move onto them. If it moves to the past, a new timeline appears, and from then on both players have to play on two boards, and then maybe on five or ten. The community strategy guide says it directly, "the piece values are different in 5D, although no exact values have been agreed upon" (Tones, n.d.). One player on a forum suggests that a Rook is worth 3 and a Queen 15 (ISaveChesspapers, 2025). The engine Kairos, whose weights were fitted to its own games, has the Rook a little above the Knight (Sissala, 2026a), while the other well-known engine, ftxi, has the Knight at more than twice the Rook (ftxi, 2026). They can't both be right, unless the question is badly asked, and that is also possible.

So the question I want to answer is simple to say. How much is each piece worth in 5D Chess, and why?

The "why" matters to me as much as the number. If I only fitted numbers to games, I would get an answer I couldn't explain, and I wouldn't know if it would still hold for a longer game or for a position with more timelines. If I only counted moves on empty boards, I would get a clean formula that could be completely wrong about the real game, because real boards are full of pieces. For this reason the paper does both and then looks at the gap between them.

## 1.2 What I ask

I split the main question into five smaller ones, so that each of them can be answered with a calculation or with data.

1. How many moves does each piece have on average if all of the boards are empty, and how does this depend on the number of turns and timelines?
2. What does "being a piece up" even mean when there are several boards at the same time, and which way of counting material predicts the result best?
3. What values do the pieces get if I estimate them from the results of real games or take them away at the start, and is the Rook really below the Knight?
4. Do these values change when there are more turns or more timelines, and how much is a timeline advantage worth?
5. Where on the boards is a piece most valuable, and does an engine play better if it uses the new values?

The paper adds four things to what was known.

- Exact mobility formulas for every piece on a multiverse of any shape, and the result that a Rook which stands still blocks its own past (Sections 5 to 11).
- A measurement of how many of these moves are left on the boards of real games (Section 14).
- Piece values estimated from the results of games, with margins of error, and a repeat on games that weren't used before (Section 16).
- Games in which a piece is taken away at the start or in the middle, so that nobody chose to lose it, with two engines and with plans fixed before the games (Sections 17 and 19).

I can answer the first question completely. I can answer the second, third and fourth partly, with the data that exists today. I answer the first half of the fifth with two experiments in Section 19, while whether an engine plays better with the new values is still only a plan, and I say so where it comes up.

# 2. How 5D Chess works

## 2.1 Four axes, not five

The game is called 5D Chess, but a piece can only move along 4 axes. The first two are the normal ones, the file $x$ (the letters a to h) and the rank $y$ (the numbers 1 to 8). The third is the turn $t$. The fourth is the timeline $l$. Every square in the game can be written as four numbers $(x, y, t, l)$, so "the square e4 on the board of turn 5 in timeline 1" is one exact place.

One step along any axis has length 1. On the files and ranks this is obvious. On the timeline axis, one step is the neighbouring timeline. On the turn axis, one step is one *full* turn, and this needs an explanation. Every move by either player creates a new board to the right of the old one, so in one timeline the boards alternate between positions where White is to move and positions where Black is to move. A White piece always lands on a board where it's White's turn, so if it goes one step into the past, it skips over the board that belongs to Black. One step in time is therefore two boards to the left on the screen, but only one full turn.

![**Figure 1.** A position with several timelines. The boards with a highlighted border are the ones where the player can move now. Every row is a timeline, and time goes from left to right.](figures/fig1_active_boards.png)

## 2.2 How a new timeline appears

The past can't be changed, and this is the rule that makes everything else happen. If a piece moves to a board in the past, that board isn't altered. The game makes a copy of it, puts the piece on the copy, and the copy becomes the start of a new timeline (Figure 2). The old timeline continues without the piece that left, and now there are two.

![**Figure 2.** A piece moves back in time. The original timeline stays as it was, and a new one starts from a copy of the old board.](figures/fig2_timeline_branching.png)

The timeline that was there at the start has number $l = 0$. Timelines that White creates get positive numbers, $1, 2, 3$ and so on, and timelines that Black creates get negative numbers. The boards of both players are drawn on the two sides of the original timeline, so the multiverse grows in both directions.

A piece can also move to the last board of another timeline, without going to the past. In this case no new timeline is needed, because the position there simply continues with one more piece.

## 2.3 The present, and timelines that don't count

A player can only move on the *last* board of a timeline. I will call this board the tip of the timeline. The boards before it are the past, and pieces on them can't move anymore, although other pieces can still land there.

With several timelines, the tips are often at different turns. The Present is the earliest of these tips (as long as its timeline counts, which I explain in a moment), and a player must make enough moves to push the Present to the opponent's turn. One "turn" of a player can therefore be several moves on several boards, and from now on I call everything a player does before passing the turn an *action*.

Not every timeline counts for the Present. Each player may only have one more *active* timeline of their own than the opponent has created. If White has created 3 timelines and Black has created 1, then White's third one is *inactive*. It exists, and pieces can move there, but nobody has to play on it. More precisely, if White has created $L_W$ timelines and Black has created $L_B$, the active timelines are those with

$$-(L_W + 1) \le l \le L_B + 1.$$

So for example with $L_W = 3$ and $L_B = 1$ the limit on White's side is $L_B + 1 = 2$, which means that timelines 1 and 2 are active and timeline 3 is not.

This rule creates the most important strategic idea of the game, which is called *timeline advantage*. The player who has created fewer timelines has it, because they can still create an active one, while the other player can't. The strategy guide compares it with football, as if every shot on goal gave the other team a free penalty kick. It also says that "most players agree that timeline advantage is worth more than a queen" (Tones, n.d.), and I will come back to this sentence later.

The game ends when a player can't stop their King from being captured. It doesn't have to be a King on the latest board. If *any* King on *any* board can be captured, including the Kings in the past, that player is in check, and one mate on one board is enough to lose the whole game.

## 2.4 How the pieces move

In normal chess, a Rook moves along one axis at a time (a file or a rank), and a Bishop moves along two axes at the same time, by the same distance on both. If we describe the pieces like this, the step to four dimensions needs no new idea. A Rook in 5D Chess still moves along exactly 1 axis and a Bishop along exactly 2, but now there are 4 axes to choose from. The Queen can use 1, 2, 3 or 4 axes at once. The game also has pieces that use exactly 3 and exactly 4 axes, which are called the Unicorn and the Dragon, and they only appear in some variants.

I can count the directions of each piece from this description, first as if every axis could be used both ways. If a piece uses $m$ axes, there are $\binom{4}{m}$ ways to choose them, and on each chosen axis it can go forward or backward, so there are $2^m$ combinations of signs. The number of directions would be

$$\binom{4}{m} \cdot 2^m,$$

which gives 8 for the Rook ($m = 1$), 24 for the Bishop ($m = 2$), 32 for the Unicorn ($m = 3$) and 16 for the Dragon ($m = 4$). The Queen has all of them, $8 + 24 + 32 + 16 = 80$.

But this is too many, because the turn axis doesn't work both ways. A piece can only move from the last board of its timeline, and after that board there is nothing yet. So it can go to the past, but not to the future. If all timelines end at the same turn, every direction that goes forward in time has to be removed.

To count what is left, I split the directions into two groups. If a piece doesn't use the turn axis, it chooses its $m$ axes from the other three, and each of them works both ways. If it does use the turn axis, it chooses only $m - 1$ of the other three, and on the turn axis it has just one option, which is back. Together that is

$$\binom{3}{m} \cdot 2^m + \binom{3}{m - 1} \cdot 2^{m - 1},$$

which gives

- $3 \cdot 2 + 1 \cdot 1 = 7$ directions for the Rook,
- $3 \cdot 4 + 3 \cdot 2 = 18$ for the Bishop,
- $1 \cdot 8 + 3 \cdot 4 = 20$ for the Unicorn,
- $0 + 1 \cdot 8 = 8$ for the Dragon.

The Queen now has $7 + 18 + 20 + 8 = 53$. I can check this in another way. On each of the three normal axes the Queen can go forward, backward or not at all, and on the turn axis it can only go backward or not at all. That is $3^3 \cdot 2 = 54$ combinations, and one of them is not moving anywhere, so 53 are left.

There is one exception. Timelines don't always end at the same turn, so a piece on a timeline that is behind can go forward in time if it *also* changes to a timeline that is further ahead. It can never go forward inside its own timeline. A Rook uses only one axis, so it can't do both at once, and it can never move to the future. The other pieces can get some of their directions back, and the last column of Table 1 shows the most they could have. In the first sections I assume that all timelines end at the same turn, so there is no future at all, and I add the exception in Section 7.

This small calculation already hints at the main result. In normal chess, there are 2 axes, so the Rook has $\binom{2}{1} \cdot 2 = 4$ directions and the Bishop has $\binom{2}{2} \cdot 4 = 4$. They are equal. In 5D Chess the Rook has 7 and the Bishop 18. The two new axes gave the Rook 3 more directions and the Bishop 14 more.

**Table 1.** How the pieces move. "Both ways" counts every axis in both directions, "No future" is when all timelines end at the same turn, and "At most" is when another timeline is further ahead.

| Piece | Axes used | Movement | Both ways | No future | At most |
|:---|:--:|:----------------------------------|:--:|:--:|:--:|
| Rook | 1 | Any distance along one axis | 8 | 7 | 7 |
| Bishop | 2 | Any distance, the same on both axes | 24 | 18 | 20 |
| Unicorn (variant) | 3 | Any distance, the same on all three axes | 32 | 20 | 28 |
| Dragon (variant) | 4 | Any distance, the same on all four axes | 16 | 8 | 16 |
| Princess (variant) | 1 or 2 | Rook and Bishop together | 32 | 25 | 27 |
| Queen | 1 to 4 | Rook, Bishop, Unicorn and Dragon together | 80 | 53 | 71 |
| King | 1 to 4 | One step in any Queen direction | 80 | 53 | 71 |
| Knight | 2 | Two steps along one axis and one along another, jumps over everything | 48 | 36 | 40 |
| Pawn | 1 or 2 | One step towards the opponent, along the rank or along the timelines. Captures diagonally, either on the board or across turn and timeline | 2 + 4 | 2 + 3 | 2 + 4 |
| Brawn (variant) | 1 or 2 | Like a Pawn, with 4 more capturing directions | 2 + 8 | 2 + 7 | 2 + 8 |

For the Knight, I choose the axis with two steps (4 ways), then the axis with one step (3 ways), and then both signs (4 ways), so there are $4 \cdot 3 \cdot 4 = 48$ jumps. Half of them, 24, use the turn axis, and half of those go to the future, so $48 - 12 = 36$ are left. In normal chess the same count gives $2 \cdot 1 \cdot 4 = 8$, which is the familiar number.

There is one more rule that I need. Pieces that slide, such as the Rook, the Bishop and the Queen, can't pass through other pieces, and they also can't pass through a place where there is no board. If a timeline started at turn 5, there are no boards before it, and a Rook going back in time stops there like it would at the edge of a normal board. Only the Knight doesn't care, because it jumps. This difference will matter a lot.

Both engines that I use follow this rule. The description of the rules of ftxi says that "an absent intermediate board interrupts a sliding move", while a Knight "does not require intermediate squares or boards to exist" (ftxi, 2026). I also checked the moves that Kairos lists in 5,651 positions from random games that travel in time a lot (Appendix B). In all 2,288 cases where a sliding piece could have reached a board behind a missing one, Kairos lists no such move, and all 866 jumps of a Knight over a missing board are there. Two programs written by other people agree. In the same positions 5d-chess-js (Wu, 2021) lists exactly the same moves as Kairos, and 5dcol (ForkKILLET, 2026) lists the same moves to other boards and differs only on castling and en passant within one board. And none of the 6,889 moves to another board in human games crosses a missing board.

# 3. What is already known

## 3.1 Values in normal chess

The first serious attempts to calculate piece values used the number of moves. Pratt (1799) gave a numerical scale with the Pawn as a unit, and Taylor (1876) calculated how many squares each piece attacks on average on an empty board. This average is called *mobility*, and it is where I start as well. Feys (2026) turned the same idea into an exact theory for a board of any size, where the strength of a piece is the chance that a randomly chosen move from one square to another is legal for it.

Mobility gets the rough order right, but it's known to give sliding pieces too much. On an empty board the Rook has 14 moves and the Knight has 5.25, so the Rook looks almost three times better, while in practice it's 5 against 3. People who design new pieces therefore separate the "ideal" value, counted on an empty board, from the "practical" value in a real game (Betza, 1996–2000; Cazaux & Muller, 2023). That distinction is basically the plan of this paper.

The other approach starts from games. Kaufman (1999, 2021) compared the results of strong players when the material on both sides was unequal, and got about 3.5 for the minor pieces, 5.25 for the Rook and 10 for the Queen. Engine programmers do something similar with a method called Texel tuning, where the weights of the evaluation are changed until they predict the results of games as well as possible (Österlund, 2014). Pav (2025) did it properly as a statistical model, on millions of games from the website Lichess, for normal chess and several variants. His paper is the closest to the regression in Sections 15 and 16, and I use his design as a template. Beal and Smith (1997) let a program learn the values of the pieces from games against itself. For variants, Droste and Fürnkranz (2008) showed with computer self-play that a change in the rules can turn the usual order of pieces around, and Tomašev et al. (2020) tested new rules with AlphaZero. So an unusual order in 5D Chess wouldn't be a surprise in itself.

The games with a missing piece in Section 17 also have a predecessor. Muller (2008, 2015) measures the pieces of chess variants by letting an engine play itself from starts in which one side has different material, so that the difference he wants to study is in the game "from the very beginning". My games without a piece and my games with exchanged pieces follow the same idea. What I add is a game with several boards, pieces taken away in the middle of real games, and plans that were fixed before the games.

## 3.2 What players and engines say about 5D Chess

For 5D Chess there are opinions from players and weights inside engines. I collected them in Table 2. The engine values are read directly from the source code, and they mean "how much the engine thinks this piece is worth when it compares two positions".

**Table 2.** Piece values in Pawns, from opinions and from the source code of engines. For ftxi the Pawn is practically 0, so its raw numbers are given and only the comparison between its pieces makes sense.

| Source | Pawn | Knight | Bishop | Rook | Queen | Where it comes from |
|:-------|:--:|:--:|:--:|:--:|:--:|:---------------|
| Normal chess | 1 | 3 | 3 | 5 | 9 | Tradition |
| Kaufman (2021) | 1 | 3.5 | 3.5 | 5.25 | 10 | Human and engine games, normal chess |
| Forum post (2025) | 1 | 5 | 5 | 3 | 15 | One player's opinion |
| MageAI-5D (MageOfficial, n.d.) | 1 | 4 | 4 | 3 | 12 | Set by hand, in an engine that evaluates only the first timeline |
| cwmtt (penteract, n.d.) | 1 | 4.5 | 5 | 3 | 12 | Set by hand |
| Kairos, first version | 1 | 4 | 4.5 | 3.3 | 12.5 | Set by hand |
| Fractal, starting values | 1 | 4 | 4.5 | 3.5 | 12 | Set by hand, to be replaced by fitted ones |
| Kairos, tuned | 1 | 1.75 | 3.21 | 1.95 | 5.09 | Fitted to its own games |
| ftxi, trained (raw) | 0.0006 | 0.0782 | 0.1755 | 0.0360 | 0.2947 | Fitted to its own games |

A few things are clear from the table. Every source that was made for 5D Chess puts the Bishop above the Rook, which is the opposite of normal chess. Every hand-set scale also puts the Rook below the Knight. The newest engine, Fractal, starts from such a scale too, and its author warns that each value is good to about 40% (Silicon-Spider, 2026). Then there are the two engines whose weights were fitted to games. Kairos has $944.9 / 845.5 = 1.12$ Knights in a Rook, and ftxi has $0.0360 / 0.0782 = 0.46$. One says the Rook is slightly better, and the other says it's worth less than half.

Two of the sources also give a negative value to an extra King, about $-6$ Pawns in MageAI-5D and $-7$ in cwmtt. The reason is easy to see, because when a timeline is copied, the King is copied with it, and then there is one more King to protect.

## 3.3 How much the engines give for a timeline

I want to go through this number slowly, because it is easy to get wrong. Kairos has a weight for timelines, 2332.7, and its Queen is 2464.5. If we divide them, we get $2332.7 / 2464.5 \approx 0.95$, so it looks like a timeline advantage is worth a bit less than a Queen.

But the weight isn't multiplied by the timeline advantage. It's multiplied by the difference in *slots*, and a slot is an active timeline that a player can still create. In the source code White has $1 + L_B - L_W$ slots and Black has $1 + L_W - L_B$ (both are limited to between 0 and 4). If Black has created one timeline more than White, White has 2 slots and Black has 0. The difference is 2, not 1, because the same timeline gives White one slot and takes one from Black. So one timeline of advantage is worth

$$\frac{2 \cdot 2332.7}{2464.5} \approx 1.89 \text{ Queens}.$$

Kairos then subtracts something for Queens and Bishops that are still on the board. This second weight is $-98.2$ and it's multiplied by the slot difference and by a number from 0 to 8, which is 8 when both sides still have all of their Queens and Bishops. In that case

$$\frac{2 \cdot 2332.7 - 98.2 \cdot 2 \cdot 8}{2464.5} = \frac{3094.2}{2464.5} \approx 1.26 \text{ Queens}.$$

So Kairos values one timeline at somewhere between 1.3 and 1.9 Queens, and this agrees with the strategy guide, which said "more than a queen". (There are a few smaller timeline terms in the code that depend on threats and on who is to move, and I left them out.) In ftxi the main timeline weight is $0.2229$, which is $0.2229 / 0.2947 \approx 0.76$ of a Queen per timeline, or about 0.93 if I add the other timeline counts that change at the same moment.

It is also interesting that the correction in Kairos is negative. A strong player called Mage had suggested the opposite, that a timeline is worth *more* while there are many heavy pieces left to attack with. Kairos has a term for exactly this idea, and the fitting gave it the other sign. Whether these weights do anything in play is a separate question, and Section 17.10 tests it by setting them to zero.

## 3.4 Chess in more dimensions

There is also some mathematics about chess on boards with more than two dimensions, for example about placing Queens that don't attack each other (Barr & Rao, 2007; Kunt, 2024) or about the share of safe squares (Cashman et al., 2026). The closest to my work is Rinaldi and Chiru (2026), who derived exact mobility formulas for a four-dimensional board of size $8 \times 8 \times 8 \times 8$. The difference is that their board is a complete block that never changes. In 5D Chess the third and fourth dimension start at size 1 and grow during the game, they grow unevenly, a piece can only start from the last board of a timeline, and it usually can't go forward in time at all.

On the engine side, Strah Hren (2026) wrote a bachelor's thesis about a 5D Chess engine, and it uses the normal values 1, 3, 3, 5 and 9. That is a reasonable choice if there is nothing better, and it shows that there *is* nothing better that everyone could use.

## 3.5 What is missing

I haven't found a study that estimates 5D piece values from games with a margin of error, or one that derives mobility for the kind of multiverse that really appears in the game. I also haven't found any measurement of how many moves the pieces have in real 5D positions. I say "haven't found" on purpose, since a lot of the knowledge about this game is on Discord servers and in shared documents, and not finding something there doesn't mean that it doesn't exist.

# 4. Counting moves on a normal board

## 4.1 What I count

For one piece on one square I count the squares it could move to if there was nothing else on the board. Then I do this for every square it could start from, and I take the average. If $F$ is the set of starting squares, $|F|$ is how many there are, and $m_p(q)$ is the number of moves that piece $p$ has from square $q$, the mobility is

$$\overline{M}(p) = \frac{1}{|F|} \sum_{q \in F} m_p(q).$$

The average is needed because the number of moves depends on the square. A Knight in the corner has 2 moves and a Knight in the middle has 8, and neither of them alone describes "a Knight".

For starters, I do this on one normal board, where $|F| = 64$. The result is well known, but I need it for two reasons. It's the baseline that I compare everything with, and it lets me check the general formulas later, because with 1 turn and 1 timeline they have to give the same numbers.

## 4.2 Rook, Bishop, King and Knight

**Rook.** From any square, a Rook can reach the 7 other squares of its file and the 7 other squares of its rank. It doesn't matter where it stands, so the average is

$$\overline{M}(R) = 7 + 7 = 14.$$

**Bishop.** Here the square does matter. If the Bishop is on the edge, it can reach 7 squares. On the ring of squares one step closer to the center it can reach 9, then 11, and from the 4 squares in the middle 13. The edge has 28 squares, the next ring has 20, the next 12 and the center 4, which together is 64. So

$$\overline{M}(B) = \frac{28 \cdot 7 + 20 \cdot 9 + 12 \cdot 11 + 4 \cdot 13}{64} = \frac{196 + 180 + 132 + 52}{64} = \frac{560}{64} = 8.75.$$

**Queen.** The Queen moves like a Rook or like a Bishop, and those two never reach the same square, so I can add them without counting anything twice,

$$\overline{M}(Q) = 14 + 8.75 = 22.75.$$

**King.** The 36 squares that are not on the edge have all 8 neighbours. The 24 edge squares that aren't corners have 5, and the 4 corners have 3,

$$\overline{M}(K) = \frac{36 \cdot 8 + 24 \cdot 5 + 4 \cdot 3}{64} = \frac{288 + 120 + 12}{64} = \frac{420}{64} = 6.5625.$$

**Knight.** If I write the number of jumps into every square (Figure 3), 4 corners have 2, 8 squares have 3, 20 squares have 4, 16 squares have 6 and the 16 central squares have 8. So

$$\overline{M}(N) = \frac{4 \cdot 2 + 8 \cdot 3 + 20 \cdot 4 + 16 \cdot 6 + 16 \cdot 8}{64} = \frac{8 + 24 + 80 + 96 + 128}{64} = \frac{336}{64} = 5.25.$$

![**Figure 3.** The number of moves from every square of one empty board. The title of each board gives the sum and the average.](figures/fig_2d_mobility.png)

## 4.3 What this gets right and wrong

To compare this with the usual values, I can scale it so that the Knight is 3. That means dividing by $5.25 / 3 = 1.75$.

**Table 3.** Mobility on one empty board, next to the traditional values.

| Piece | Average moves | Scaled so that the Knight is 3 | Traditional value |
|:--|:--:|:--:|:--:|
| Knight | 5.25 | 3.00 | 3 |
| King | 6.56 | 3.75 | not given |
| Bishop | 8.75 | 5.00 | 3 |
| Rook | 14.00 | 8.00 | 5 |
| Queen | 22.75 | 13.00 | 9 |

The order is mostly right, but all of the sliding pieces are too high. The reason is that on a real board something usually stands in the way of a Rook, whereas a Knight just jumps over it. So in normal chess, empty-board mobility is wrong in a predictable direction, and it's too kind to the pieces that slide. I expect the same in 5D Chess, and later I can measure how large the error is.

It's tempting to keep the number 1.75 and use it for 5D Chess too, so that "5D Pawns" and "normal Pawns" are the same unit. I tried this at first and it doesn't work. In 5D every piece has more moves, because there are more boards, so dividing by a constant from normal chess makes every piece look more valuable (the Queen gets to about 42 to 58 "Pawns" on the multiverses in the next sections). A value only means something compared with the other pieces in the same game. For this reason, from here on I only compare 5D pieces with other 5D pieces.

# 5. Adding turns and timelines

## 5.1 The simplest multiverse

Now I add the two new axes. I assume that there are $L$ timelines, that all of them started at turn 1, and that all of them are now at turn $T$. If we draw the boards in a grid, with turns going right and timelines going up, they fill a rectangle of $T \times L$ boards. I'll call this multiverse the *box*.

This isn't realistic, because a new timeline always starts later than the one it came from, or at least it can't have boards from before it was created. But the box is a good first step. It has the most boards that are possible for a given $T$ and $L$, so no real multiverse of that size can give a piece more moves, and the formulas are short enough to see what is going on.

A player moves from the last boards, so the starting squares are the $64L$ squares at turn $T$. Nothing exists after turn $T$, which means that a piece can go back in time but not forward. The other three axes are free in both directions. This is the same limit as in Section 2.4, and all of the formulas from here on include it.

## 5.2 One formula for every sliding piece

Instead of deriving the Bishop, the Unicorn and the Dragon separately, I can do it once for any number of axes. The idea is to fix a direction and a distance and ask from how many squares this move stays on the board.

Let's take a piece that moves along $m$ axes at the same time. For now all of them can be used both ways, so the turn axis isn't one of them yet. Let their lengths be $n_1, \dots, n_m$. Suppose it moves $k$ steps. On an axis of length $n$, if it goes $k$ steps in one direction, it can't start from the last $k$ positions, so $n - k$ starting positions are left. This has to hold on every axis at once, so out of $n_1 \cdots n_m$ starting positions

$$(n_1 - k)(n_2 - k) \cdots (n_m - k)$$

work. Going the other way along an axis gives the same number by symmetry, and there are $2^m$ choices of signs. The distance $k$ can be 1, 2, 3 and so on, as long as it fits on the *shortest* axis, because after that one of the brackets becomes 0. If I add up all of the distances and divide by the number of starting positions, I get the average number of moves,

$$M(n_1, \dots, n_m) = \frac{2^m}{n_1 \cdots n_m} \sum_{k=1}^{\min(n_1, \dots, n_m) - 1} (n_1 - k) \cdots (n_m - k).$$

I can check it on the normal Bishop, with two axes of length 8,

$$M(8, 8) = \frac{4}{64}\,(7^2 + 6^2 + 5^2 + 4^2 + 3^2 + 2^2 + 1^2) = \frac{4 \cdot 140}{64} = \frac{560}{64} = 8.75,$$

which is the same as what I got by counting rings.

The turn axis is different in two ways. A piece always starts at the end of it (at turn $T$), so there is no averaging along this axis, and it can only go backward, so this axis adds no choice of sign. If the turn axis is combined with $m$ other axes, I get

$$M_T(T;\, n_1, \dots, n_m) = \frac{2^m}{n_1 \cdots n_m} \sum_{k=1}^{\min(T, n_1, \dots, n_m) - 1} (n_1 - k) \cdots (n_m - k).$$

The only place where $T$ appears is the upper limit of the sum, since the piece can't go back further than the first turn.

## 5.3 Each sliding piece in the box

Now I only have to list which combinations of axes each piece can use. The four axes are file (8), rank (8), timeline ($L$) and turn ($T$, backward only).

**Rook (one axis).** It has 7 moves along the file and 7 along the rank as before, $T - 1$ back in time, and on the timeline axis it reaches each of the other $L - 1$ timelines. So

$$\overline{M}(R) = 14 + (T - 1) + (L - 1).$$

**Bishop (two axes).** There are six pairs. File with rank is the normal Bishop. File with timeline and rank with timeline are the same by symmetry, and so are file with turn and rank with turn. The last pair is turn with timeline. Together,

$$\overline{M}(B) = M(8, 8) + 2\,M(8, L) + 2\,M_T(T; 8) + M_T(T; L).$$

**Unicorn (three axes).** There are four triples, one for each axis that is left out,

$$\overline{M}(U) = M(8, 8, L) + M_T(T; 8, 8) + 2\,M_T(T; 8, L).$$

**Dragon (all four axes).** There is only one way to choose them,

$$\overline{M}(D) = M_T(T; 8, 8, L) = \frac{8}{64L} \sum_{k=1}^{\min(T, 8, L) - 1} (8 - k)^2 (L - k).$$

**Queen.** It can do all of these, and a move that uses exactly 2 axes is never the same as a move that uses exactly 3, so nothing is counted twice,

$$\overline{M}(Q) = \overline{M}(R) + \overline{M}(B) + \overline{M}(U) + \overline{M}(D).$$

## 5.4 The King and the Knight

The King moves one step, and it can use any number of axes, so it's easier to count the choices on every axis separately and multiply them. On an axis of length $n$, the King can stay where it is (from all $n$ positions) or take one step in either direction (from $n - 1$ positions each). That is $n + 2(n - 1) = 3n - 2$ combinations of a starting position and a choice. For $n = 8$ it's 22, and for the timelines it's $3L - 2$. On the turn axis, the King starts at turn $T$ and can stay or go one back, which is 2 choices if $T \ge 2$. I multiply all of them, divide by the $64L$ starting squares, and take away 1 for the choice of not moving at all,

$$\overline{M}(K) = \frac{22 \cdot 22 \cdot 2 \cdot (3L - 2)}{64L} - 1.$$

If there is only 1 turn and 1 timeline, the factor 2 becomes 1, and I get $484 / 64 - 1 = 6.5625$, which is the normal King again.

The Knight always uses exactly two axes. If both of them can be used in both directions and have lengths $a$ and $b$, there are 4 sign choices for "two steps on $a$, one on $b$" and 4 for the reverse, so

$$N(a, b) = \frac{4}{ab}\big[(a - 2)(b - 1) + (a - 1)(b - 2)\big],$$

where a bracket counts as 0 if it would be negative. For $a = b = 8$ this is $\frac{4}{64}(42 + 42) = 5.25$, as it should be. If one of the two axes is the turn axis, the Knight can go back one turn and two steps along $a$, or back two turns and one step along $a$. Each has 2 signs, so if $T \ge 3$,

$$N_T(a) = \frac{2}{a}\big[(a - 1) + (a - 2)\big].$$

Adding all six pairs of axes gives

$$\overline{M}(N) = N(8, 8) + 2\,N(8, L) + 2\,N_T(8) + N_T(L).$$

## 5.5 An example with 5 turns and 3 timelines

To see these formulas work, I take $T = 5$ and $L = 3$ and go through all of the pieces. A position like this is quite normal in a short game.

The Rook is immediate,

$$\overline{M}(R) = 14 + 4 + 2 = 20.$$

For the Bishop I need three new terms. On the file and timeline axes the shortest length is 3, so $k$ is 1 or 2,

$$M(8, 3) = \frac{4}{24}(7 \cdot 2 + 6 \cdot 1) = \frac{4 \cdot 20}{24} \approx 3.33.$$

With the turn and the file, it can go back up to 4 turns,

$$M_T(5; 8) = \frac{2}{8}(7 + 6 + 5 + 4) = 5.5,$$

and with the turn and the timeline, it runs out of timelines first,

$$M_T(5; 3) = \frac{2}{3}(2 + 1) = 2.$$

Together,

$$\overline{M}(B) = 8.75 + 2 \cdot 3.33 + 2 \cdot 5.5 + 2 \approx 28.42.$$

For the Unicorn,

$$M(8, 8, 3) = \frac{8}{192}(7 \cdot 7 \cdot 2 + 6 \cdot 6 \cdot 1) = \frac{8 \cdot 134}{192} \approx 5.58,$$

$$M_T(5; 8, 8) = \frac{4}{64}(7^2 + 6^2 + 5^2 + 4^2) = \frac{4 \cdot 126}{64} = 7.875,$$

$$M_T(5; 8, 3) = \frac{4}{24}(7 \cdot 2 + 6 \cdot 1) \approx 3.33,$$

so

$$\overline{M}(U) = 5.58 + 7.875 + 2 \cdot 3.33 \approx 20.13.$$

The Dragon gives

$$\overline{M}(D) = \frac{8}{192}(7^2 \cdot 2 + 6^2 \cdot 1) = \frac{8 \cdot 134}{192} \approx 5.58,$$

and the Queen is the sum,

$$\overline{M}(Q) = 20 + 28.42 + 20.13 + 5.58 \approx 74.13.$$

For the King,

$$\overline{M}(K) = \frac{22 \cdot 22 \cdot 2 \cdot 7}{192} - 1 = \frac{6776}{192} - 1 \approx 34.29.$$

For the Knight, $N(8, 3) = \frac{4}{24}(6 \cdot 2 + 7 \cdot 1) \approx 3.17$, $N_T(8) = \frac{2}{8}(7 + 6) = 3.25$ and $N_T(3) = \frac{2}{3}(2 + 1) = 2$, so

$$\overline{M}(N) = 5.25 + 2 \cdot 3.17 + 2 \cdot 3.25 + 2 \approx 20.08.$$

**Table 4.** Average moves in a box with 5 turns and 3 timelines, compared with one normal board.

| Piece | One board | Box, $T = 5$, $L = 3$ | How many times more |
|:--|:--:|:--:|:--:|
| Rook | 14.00 | 20.00 | 1.43 |
| Knight | 5.25 | 20.08 | 3.83 |
| Bishop | 8.75 | 28.42 | 3.25 |
| King | 6.56 | 34.29 | 5.23 |
| Queen | 22.75 | 74.13 | 3.26 |
| Unicorn | 0 | 20.13 | (new) |
| Dragon | 0 | 5.58 | (new) |

This is the first real result. On a normal board the Rook had almost three times as many moves as the Knight. With only 3 timelines and 5 turns, the Knight has already caught up with it, and the Bishop has 42% more moves than the Rook. The Rook isn't getting worse in absolute terms, since it also gained 6 moves. The other pieces just gained much more, because every new axis can be combined with all of the old ones, and the Rook can't combine anything.

# 6. Timelines that start later

## 6.1 The staircase

In a real game, a new timeline doesn't have all of the early boards. If White goes from turn 7 back to turn 3, the new timeline starts at turn 3, and turns 1 and 2 don't exist in it. So the rectangle of boards loses its corner, and pieces can't move onto the boards that aren't there.

To describe this with a formula, I assume that every timeline starts $d$ turns later than the one before it. Timeline $l$ (counted from 1 here) starts at turn $s_l$ and has $n_l$ boards,

$$s_l = 1 + (l - 1)d,$$

$$n_l = T - (l - 1)d.$$

This looks like a staircase (Figure 4a), and I need $n_L \ge 1$ so that the last timeline still has a board. With $d = 0$ it's the box again. Of course real timelines don't start at perfectly regular gaps, so this is still an idealised shape. But with one number $d$ I can control how much of the corner is missing, and this shows which pieces depend on the missing boards.

![**Figure 4.** Three shapes of a multiverse. (a) The staircase of this section. (b) A staircase on both sides. (c) Timelines that end at different turns, where a piece can even move forward in time, and where one timeline is inactive.](figures/fig3_timeline_staircase.png)

## 6.2 What changes

Every timeline still exists at turn $T$, where the pieces start. So everything that doesn't involve going back in time stays the same, and only the moves into the past lose something.

**Rook.** From timeline $l$ it can go back $n_l - 1$ turns. I average this over all timelines,

$$\frac{1}{L}\sum_{l=1}^{L}(n_l - 1) = (T - 1) - \frac{d}{L}\sum_{l=1}^{L}(l - 1) = (T - 1) - \frac{(L - 1)d}{2},$$

because the sum of $0, 1, \dots, L - 1$ is $L(L - 1)/2$. So

$$\overline{M}(R) = 14 + (L - 1) + (T - 1) - \frac{(L - 1)d}{2}.$$

**Bishop.** When it goes back in time along a file or a rank, it stays in its own timeline, so I replace $T$ with $n_l$ and take the average. When it goes back in time *and* changes the timeline, I have to look at two directions. If it goes toward older timelines, it never meets the missing corner, because older timelines have more boards. The number of steps is limited only by the number of older timelines and by the first turn,

$$k_{\text{old}}(l) = \min(l - 1,\; T - 1).$$

If it goes toward newer timelines, it meets the stairs coming down while it goes back. After $k$ steps it's on timeline $l + k$ at turn $T - k$, and this board only exists if

$$T - k \ge 1 + (l + k - 1)d.$$

If I collect the terms with $k$ on one side, I get $k(d + 1) \le T - 1 - (l - 1)d = n_l - 1$, so the limit is

$$k_{\text{new}}(l) = \min\!\left(L - l,\; \left\lfloor \frac{n_l - 1}{d + 1} \right\rfloor\right).$$

The brackets $\lfloor\ \rfloor$ mean rounding down, since a piece can't make half a step. The Bishop is then

$$\overline{M}(B) = 8.75 + 2\,M(8, L) + \frac{2}{L}\sum_{l=1}^{L} M_T(n_l; 8) + \frac{1}{L}\sum_{l=1}^{L}\big(k_{\text{old}}(l) + k_{\text{new}}(l)\big).$$

**Unicorn and Dragon.** They use the same two limits, but now every step also costs something on the board. A move of $k$ steps that also uses one axis of the board can start from $8 - k$ of its 8 positions, and one that uses both the file and the rank from $(8 - k)^2$ of 64. With the signs on the board included,

$$\overline{M}(U) = M(8, 8, L) + \frac{1}{L}\sum_{l=1}^{L} M_T(n_l; 8, 8) + \frac{2}{L}\sum_{l=1}^{L}\frac{2}{8}\left(\sum_{k=1}^{\min(7, k_{\text{old}}(l))}(8 - k) + \sum_{k=1}^{\min(7, k_{\text{new}}(l))}(8 - k)\right),$$

$$\overline{M}(D) = \frac{1}{L}\sum_{l=1}^{L}\frac{4}{64}\left(\sum_{k=1}^{\min(7, k_{\text{old}}(l))}(8 - k)^2 + \sum_{k=1}^{\min(7, k_{\text{new}}(l))}(8 - k)^2\right).$$

The Queen is the sum of the four, as before.

**King and Knight.** They only look one or two turns back, so all that matters is how many timelines already existed at turns $T - 1$ and $T - 2$. I call these numbers $L_2$ and $L_3$ (timelines with at least 2 and at least 3 boards). Going one turn back, the King can stay in its timeline ($L_2$ cases), go to a newer one ($\max(0, L_2 - 1)$ cases) or go to an older one ($\min(L - 1, L_2)$ cases). If $c_1$ is the sum of those three,

$$\overline{M}(K) = \frac{22^2(3L - 2)}{64L} - 1 + \frac{22^2\, c_1}{64L}.$$

For the Knight,

$$\overline{M}(N) = 5.25 + 2\,N(8, L) + \frac{2}{L}\left(\frac{12}{8}L_2 + \frac{14}{8}L_3\right) + \frac{(L_3 - 1) + \min(L - 1, L_3) + (L_2 - 2) + \min(L - 2, L_2)}{L},$$

where any negative term in the numerator of the last fraction counts as 0. The part with $12/8$ is one turn back with two steps on the board, and the part with $14/8$ is two turns back with one step.

## 6.3 An example with 7 turns, 3 timelines and a gap of 2

I take $T = 7$, $L = 3$ and $d = 2$, which is the shape in Figure 4a. The timelines start at turns 1, 3 and 5, so they have 7, 5 and 3 boards.

For the Rook, the moves back in time are 6, 4 and 2, which is 4 on average, so

$$\overline{M}(R) = 14 + 2 + 4 = 20.$$

For the Bishop, I need $M_T$ for each timeline, which is $\frac{2}{8}(7 + 6 + 5 + 4 + 3 + 2) = 6.75$ for the first, $5.5$ for the second and $\frac{2}{8}(7 + 6) = 3.25$ for the third. The average is $15.5 / 3 \approx 5.17$. The limits on the diagonal are in Table 5.

**Table 5.** How far a piece can go back in time and change the timeline at once, for $T = 7$, $L = 3$, $d = 2$.

| Timeline $l$ | Boards $n_l$ | Towards older, $k_{\text{old}}$ | Towards newer, $k_{\text{new}}$ |
|:--:|:--:|:--:|:--:|
| 1 | 7 | 0 | $\min(2, \lfloor 6/3 \rfloor) = 2$ |
| 2 | 5 | 1 | $\min(1, \lfloor 4/3 \rfloor) = 1$ |
| 3 | 3 | 2 | 0 |

They add up to 6, so the last term is $6 / 3 = 2$, and

$$\overline{M}(B) = 8.75 + 2 \cdot 3.33 + 2 \cdot 5.17 + 2 = 27.75.$$

For the Unicorn, the part that goes back in its own timeline is $\frac{139}{16} \approx 8.69$, $7.875$ and $\frac{85}{16} \approx 5.31$ for the three timelines, which is $7.29$ on average. For the part that changes timelines I need $\sum(8 - k)$, which is 7 for a limit of 1 and $7 + 6 = 13$ for a limit of 2. Over the three timelines that is $13 + (7 + 7) + 13 = 40$, so

$$\overline{M}(U) = 5.58 + 7.29 + \frac{2}{3} \cdot \frac{2}{8} \cdot 40 \approx 5.58 + 7.29 + 6.67 = 19.54.$$

For the Dragon I use squares instead, 49 for a limit of 1 and $49 + 36 = 85$ for a limit of 2,

$$\overline{M}(D) = \frac{1}{3} \cdot \frac{4}{64}\,(85 + 98 + 85) = \frac{268}{48} \approx 5.58.$$

So the Queen has $20 + 27.75 + 19.54 + 5.58 \approx 72.88$ moves. All three timelines have at least 3 boards, so the King and the Knight don't notice that anything is missing, and they keep the values of the box, 34.29 and 20.08.

**Table 6.** Average moves with 7 turns and 3 timelines when the gap between the timelines grows.

| Gap $d$ | Start turns | Rook | Knight | Bishop | King | Queen | Unicorn | Dragon |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| 0 (box) | 1, 1, 1 | 22.00 | 20.08 | 30.92 | 34.29 | 79.44 | 20.94 | 5.58 |
| 1 | 1, 2, 3 | 21.00 | 20.08 | 29.75 | 34.29 | 76.92 | 20.58 | 5.58 |
| 2 | 1, 3, 5 | 20.00 | 20.08 | 27.75 | 34.29 | 72.88 | 19.54 | 5.58 |
| 3 | 1, 4, 7 | 19.00 | 17.25 | 24.25 | 29.25 | 62.33 | 15.27 | 3.81 |

The Rook loses exactly one move for every extra turn of gap, while the Knight loses nothing until the gap is 3. At $d = 2$ the Knight overtakes the Rook by a very small amount (20.08 against 20), and at $d = 3$ it falls behind again, because the third timeline has only one board left and the Knight has nowhere to jump back to. So the order of the Rook and the Knight isn't fixed. It depends on the shape of the multiverse, and this is the first sign that two engines could disagree without either of them having made a mistake.

# 7. A multiverse of any shape

## 7.1 Why the staircase isn't enough

The staircase still has three things wrong with it. Both players create timelines, so the multiverse grows on both sides of the original timeline. The tips are often at different turns, and then a piece on a tip that is behind can move *forward* in time, onto a board of another timeline that is further ahead (Figure 4c). And some timelines can be inactive, so the player doesn't have to start there.

I could write a new formula for every possible shape, but there is a better way. The board part and the multiverse part of a move are independent of each other. Whether a Bishop can go 3 squares up the file doesn't depend on which board it stands on, because every board has the same 64 squares. And whether there is a board 3 timelines up doesn't depend on the square. So I can count the two parts separately and multiply.

## 7.2 Separating the board from the multiverse

Let $S$ be the set of all boards that exist, as pairs $(t, l)$. It can be any set at all, even one with holes. Let $F$ be the set of boards that the player can move from. A direction has a board part $(\Delta x, \Delta y)$ and a multiverse part $\mu = (\Delta t, \Delta l)$, where every number is $-1$, 0 or 1.

For the board part, all that matters is how many of the two board axes are used. I call this number $a$. The number of squares from which a move of $k$ steps stays on the board is

$$B_a(k) = \begin{cases} 64 & \text{if } a = 0, \\ 8(8 - k) & \text{if } a = 1, \\ (8 - k)^2 & \text{if } a = 2, \end{cases}$$

for $k \le 7$, and for longer moves it's 0 unless $a = 0$. The first line says that if a piece doesn't move on the board at all, it can do so from every square and at any distance.

For the multiverse part, I count the boards of $F$ from which the piece can make at least $k$ steps in direction $\mu$ without meeting a missing board. I call this number $W_\mu(k)$. If $\mu = (0, 0)$, the piece stays on its board and $W$ is simply $|F|$.

A move exists if both parts exist, so the average is

$$\overline{M} = \frac{1}{64\,|F|}\sum_{\text{directions}} \sum_{k \ge 1} B_a(k)\, W_\mu(k).$$

This one line replaces every formula for sliding pieces that I had so far. The box and the staircase are just two examples of $S$. To use it, I only have to look at the drawing of the boards and count how far each of the eight multiverse directions goes.

## 7.3 The King and the Knight on any shape

For pieces that make a single step or jump I only need to know how often the board they land on exists. Let $J_\mu$ be the share of boards in $F$ for which the board at offset $\mu$ exists.

On any other board, the King can land on the same square or one of its neighbours. On average that is $22 \cdot 22 / 64 = 7.5625$ squares, the same number as before. On its own board it's one less, because it can't stay where it is. So

$$\overline{M}(K) = 7.5625\left(1 + \sum_{\mu \ne (0, 0)} J_\mu\right) - 1.$$

The Knight has four kinds of jumps. It can stay on its board, which gives 5.25. It can go one board away and two squares on the board, with $4 \cdot \frac{6}{8} = 3$ squares on average. It can go two boards away and one square on the board, with $4 \cdot \frac{7}{8} = 3.5$ squares. Or it can do the whole jump between boards and stay on the same square, which gives 1. Therefore

$$\overline{M}(N) = 5.25 + 3\sum_{\text{one board away}} J_\mu + 3.5\sum_{\text{two boards away}} J_\mu + \sum_{\text{both between boards}} J_\mu.$$

Here "one board away" means one step along the turn or the timeline axis, "two boards away" means two steps along one of them, and the last sum has the eight jumps such as two turns back and one timeline up.

## 7.4 A staircase on both sides

If White and Black branch equally, the multiverse looks like Figure 4b. I let the timelines go from $-m$ to $m$, so there are $L = 2m + 1$ of them, and timeline $l$ starts at turn $1 + |l|d$. The longest timeline is now in the middle instead of at the edge. For the Rook, the average of $|l|$ over all timelines is $m(m + 1)/(2m + 1)$, and if I write this with $L$ it becomes $(L^2 - 1)/(4L)$. So

$$\overline{M}(R) = 14 + (L - 1) + (T - 1) - \frac{L^2 - 1}{4L}\,d.$$

With 5 timelines the Rook loses $1.2d$ moves here, compared with $2d$ on the one-sided staircase. The reason is that on a two-sided staircase most timelines are close to the long middle one.

I will use one shape of this kind as my standard example in the next sections, with $T = 10$, $m = 2$ (so $L = 5$) and $d = 2$. Its timelines have 6, 8, 10, 8 and 6 boards, which is 38 boards in total. Here are the two pieces that matter the most, to show that the general formulas are easy to use.

The Rook can go back 5, 7, 9, 7 and 5 turns, which is $33 / 5 = 6.6$ on average, so $\overline{M}(R) = 14 + 4 + 6.6 = 24.6$.

For the Knight, the board one turn back always exists ($J = 1$), and the neighbouring timeline on each side exists in 4 of 5 cases ($J = 0.8$ twice). These are the offsets one board away, and they add up to 2.6. Two turns back always exists, and two timelines away exists in 3 of 5 cases on each side, which adds up to $1 + 0.6 + 0.6 = 2.2$. The jumps that happen entirely between boards add up to $0.8 + 0.8 + 0.6 + 0.6 = 2.8$. So

$$\overline{M}(N) = 5.25 + 3 \cdot 2.6 + 3.5 \cdot 2.2 + 2.8 = 5.25 + 7.8 + 7.7 + 2.8 = 23.55.$$

**Table 7.** Average moves on different shapes. "Pawn" and "Brawn" count the squares they attack. The last two rows are the shape in Figure 4c, first with all five tips and then without the inactive one.

| Shape | Pawn | Rook | Knight | Bishop | King | Queen | Unicorn | Dragon | Brawn |
|:---------|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| One board | 1.75 | 14.00 | 5.25 | 8.75 | 6.56 | 22.75 | 0 | 0 | 1.75 |
| Box, $T = 7$, $L = 5$ | 2.55 | 24.00 | 23.55 | 38.25 | 38.33 | 101.44 | 29.94 | 9.25 | 5.75 |
| One-sided, $d = 1$ | 2.55 | 22.00 | 23.55 | 34.85 | 38.33 | 93.38 | 27.79 | 8.74 | 5.75 |
| Two-sided, $d = 1$ | 2.55 | 22.80 | 23.55 | 36.85 | 38.33 | 98.41 | 29.51 | 9.25 | 5.75 |
| Two-sided, $d = 2$ | 2.55 | 21.60 | 23.55 | 33.65 | 38.33 | 89.94 | 26.46 | 8.22 | 5.75 |
| Uneven tips | 2.55 | 19.60 | 20.05 | 26.45 | 33.79 | 74.12 | 20.39 | 7.69 | 4.65 |
| Uneven, active only | 2.25 | 20.25 | 20.88 | 27.12 | 33.03 | 74.02 | 19.77 | 6.88 | 3.94 |

In almost every row with several timelines the Knight has about as many moves as the Rook or more, and the Bishop is always far above both.

# 8. What happens when the multiverse gets large

## 8.1 Getting rid of the sums

The formulas for the box still have sums in them. They can be removed with the well-known formulas

$$\sum_{k=1}^{m} k = \frac{m(m + 1)}{2},$$

$$\sum_{k=1}^{m} k^2 = \frac{m(m + 1)(2m + 1)}{6},$$

$$\sum_{k=1}^{m} k^3 = \left(\frac{m(m + 1)}{2}\right)^2.$$

I show it for one term. If there are at least 8 timelines, a move that uses a file and the timeline axis can have up to 7 steps, because the file is now the shorter axis. So

$$\sum_{k=1}^{7}(8 - k)(L - k) = \sum_{k=1}^{7}\big(8L - (8 + L)k + k^2\big) = 56L - 28(8 + L) + 140 = 28L - 84,$$

and then

$$M(8, L) = \frac{4}{8L}(28L - 84) = 14 - \frac{42}{L}.$$

If I do the same with every term, and assume that $T \ge L \ge 8$, each piece in the box gets a very short formula,

$$\overline{M}(R) = T + L + 12,$$

$$\overline{M}(B) = L + 49.75 - \frac{84}{L},$$

$$\overline{M}(Q) = T + 2L + 133.5 - \frac{252}{L},$$

$$\overline{M}(N) = 28.75 - \frac{26}{L},$$

$$\overline{M}(K) = 44.375 - \frac{30.25}{L},$$

$$\overline{M}(U) = 54.25 - \frac{126}{L},$$

$$\overline{M}(D) = 17.5 - \frac{42}{L}.$$

For example, the Bishop has $8.75$ on its own board, $2 \cdot (14 - 42/L)$ with the timelines, $2 \cdot 7$ with the turns, and $L - 1$ on the turn and timeline diagonal, and all of it adds up to $L + 49.75 - 84/L$.

## 8.2 Two kinds of sliding pieces

On normal boards of growing size, Feys (2026) proved that pieces split into two groups. The sliding pieces get more and more moves as the board grows, while the Knight and the King don't. In 5D Chess the board stays 8 by 8 and only the number of turns and timelines grows, and the split is different.

Every move of a Unicorn uses at least one axis of the board, because there are only two other axes and it needs three. A Dragon always uses both. So none of their moves can ever be longer than 7 steps, no matter how large the multiverse is, and their mobility has a ceiling. The formulas show it, since $54.25 - 126/L$ can't pass $54.25$. In this sense the Unicorn and the Dragon behave like a Knight, although they slide.

The Rook, the Bishop, the Princess and the Queen have at least one direction that doesn't touch the board at all. The Rook can go straight back in time or straight across the timelines, and the Bishop can go along the diagonal between the two. Those moves can be as long as the multiverse is. So these four pieces keep growing forever, the Rook with $T + L$ and the Bishop with whichever of the two is smaller.

![**Figure 5.** Average moves on empty boards, on two-sided staircases. (a) More timelines help every piece, but the Rook the least of the sliding pieces. (b) After about turn 10, more turns help only the Rook (and the Queen and Princess, which are not drawn), and only if its past is open. The dashed line is a Rook that stood still on the last turn, which I explain in Section 11.](figures/fig4_4d_mobility_scaling.png)

So in theory, if a game was long enough, the Rook would win in the end. Figure 5b shows when this happens. With 5 timelines and a gap of 2, the Rook passes the Knight at about turn 9 and the Bishop only at about turn 25. Real games rarely get that far, since a typical human game ends around turn 7 to 15. But there is a bigger problem with this argument, and it's the subject of Section 11.

# 9. The other pieces

## 9.1 The Pawn

The Pawn needs its own section, because it's the unit that all of the values are measured in. In 5D Chess a Pawn moves *towards the opponent*, and this has two meanings. It can move one rank forward, as usual, or one timeline towards the opponent's side of the multiverse. White creates timelines upwards (positive $l$), so White's Pawns go down towards Black's timelines, and Black's Pawns go up.

Its captures are diagonal in the same two senses. It can capture one file to the side and one rank forward, or one turn away (back or forward) and one timeline towards the opponent. That makes 4 attacked squares, while a normal Pawn has 2. If $\ell$ is the direction of the opponent's timelines, the average number of attacked squares on the ranks where a Pawn can stand is

$$\overline{M}_{\text{cap}}(P) = \frac{2 \cdot 7}{8} + J_{(-1, \ell)} + J_{(+1, \ell)}.$$

The first part is 1.75, because a Pawn on the a-file or the h-file can only capture to one side. If all timelines are at the same turn, there is no board in the future, so the last term is 0 and the second can be at most 1. A Pawn therefore attacks at most $2.75$ squares, which is 1.57 times as many as in normal chess. On the two-sided example with 5 timelines it's 2.55.

Compare this with the Knight, which went from 5.25 to 23.55 on the same shape, 4.5 times as many, and the Bishop and Queen, which are similar. The Pawn gains the least of all pieces. So if everything is measured in Pawns, we should expect all of the other pieces to look expensive in 5D Chess, simply because the unit is small. This also explains why the forum scale gives a Queen 15 Pawns, and why I will show values relative to the Bishop as well.

There is a small surprise as well. On a one-sided staircase the White and the Black Pawns are not equal, because one side walks towards longer timelines and the other towards shorter ones. With $T = 7$, $L = 3$ and $d = 3$, a White Pawn attacks 2.42 squares on average and a Black one 2.08. On a two-sided staircase they are the same.

## 9.2 Brawn, Princess and Common King

The Brawn is a stronger Pawn from some variants. It has the four captures of a Pawn and four more that mix the board with the multiverse. They go one rank forward and one timeline forward, one file to either side and one timeline forward, or one rank forward and one turn back. The average is

$$\overline{M}_{\text{cap}}(\text{Br}) = 1.75 + J_{(-1, \ell)} + J_{(+1, \ell)} + (1 + 1.75)\,J_{(0, \ell)} + J_{(-1, 0)},$$

which is 5.75 with 5 timelines, so more than twice a Pawn.

The Princess moves like a Rook or a Bishop, and those moves never overlap, so $\overline{M}(\text{Princess}) = \overline{M}(R) + \overline{M}(B)$ on every shape. The Common King moves like a King, but it can be captured like any other piece, so it can use its 38.33 moves for fighting. The real King can't really do this, since stepping forward puts the whole game at risk.

# 10. Which squares a piece can ever reach

Mobility only counts one move. There is another question, which is whether a piece can reach every square if it's given enough moves. In normal chess a Bishop can't. If it starts on a light square, it stays on light squares for the whole game, and this is one reason why it's worth only about as much as a Knight, although it has more moves.

The argument in normal chess is that every Bishop move changes the file and the rank by the same amount, so the sum $x + y$ changes by an even number, and whether it's even or odd never changes. In four dimensions, a Bishop changes two of the four coordinates by the same amount. So now it's the sum $x + y + t + l$ that always stays even or always stays odd.

If the multiverse stood still, the Bishop would be stuck on half of all four-dimensional squares, like in normal chess. But in 5D Chess time passes by itself. When the player makes a move on a board, a new board appears, and the Bishop that stayed on its square is now at turn $t + 1$. Its file, rank and timeline didn't change, but the sum did, from even to odd. So the thing that kept the Bishop on one colour is broken by simply waiting. And one move is enough to reach the other colour, even with a single timeline. From turn 2 or later, the move $(+1, 0, -1, 0)$ goes one file to the right and one turn back, so the Bishop lands on a square of the other colour, on a copy of the board one turn earlier in a new timeline.

So a 5D Bishop can reach every square, and the main weakness of the normal Bishop disappears. This doesn't show up in mobility at all, so it's an additional reason to expect the Bishop to be strong.

The Dragon is the opposite case. It always changes all four coordinates by the same amount $k$, so $x$ and $y$ always change together. Then $x + y$ changes by $2k$, $0$ or $-2k$, and this is always even. Passing turns and creating timelines change $t$ and $l$, but they never change the square on the board. So nothing in the game can ever break this, and a Dragon that starts on a light square stays on light squares on every board, in every timeline, forever.

The Unicorn has no such limit. On the static two-way four-dimensional lattice of Table 8's first column, it's enough to find one combination of its moves that ends one square away from where it started, since then it can go anywhere. Such a lattice combination is

$$(+1, +1, +1, 0) + (+1, -1, 0, +1) + (-1, 0, -1, -1) = (+1, 0, 0, 0),$$

where the first step uses the two-way turn axis of the static lattice (in an actual game, a piece can't move forward in time inside its own timeline, and turns advance on their own instead).

**Table 8.** The share of all squares that a piece can reach with enough moves. I checked it with a search on a small multiverse with axes of length 4.

| Piece | If nothing ever changed | When turns pass | When timelines can also appear | Stuck on one colour? |
|:-----|:--:|:--:|:--:|:--:|
| Rook, Knight, King, Queen, Princess | all | all | all | No |
| Unicorn | all | all | all | No |
| Bishop | 1/2 | all | all | No |
| Dragon | 1/8 | 1/4 | 1/2 | **Yes** |

# 11. A piece that blocks its own past

## 11.1 The idea

So far all of the boards were empty. In a real game they aren't, and most of what blocks a piece depends on the position. But there is one kind of blocking that I can calculate without knowing the position, because the piece does it to itself.

Think of a Rook on a1 that hasn't moved for 10 turns. On the board one turn ago, there is a Rook on a1. It's the same Rook, or more precisely the copy of it that stayed in the past. If the Rook now wants to go straight back in time, the first square on its way is a1 on the previous board, and its own piece is standing there. It can't go through it, and it can't capture its own piece. The whole way into the past is closed (Figure 6). This is only the ordinary rule that a piece can't pass or land on its own piece, used on the board one turn ago, and the engines play it this way. In the positions of Section 2, a Rook had its own piece on its square one turn earlier 25,071 times, and Kairos never lists a move straight back for it. In all 1,147 cases where that square was empty, it lists the move. Human players play it the same way. In 3,957 recorded human games a Rook, Queen or Princess could have passed its own earlier copy to an empty square further back 40,813 times, if the copy didn't block it, and nobody ever did, while they took 764 of the 27,910 straight moves back that the rule allows (Appendix B). The Queen and the King behave the same.

![**Figure 6.** Why a Rook that stands still can't go back in time. (a) The copy of the Rook from one turn ago blocks the way. (b) If the Rook has just moved to this square, the square was empty before, and the way is open.](figures/fig_own_past.png)

This is only a problem for a piece that goes *straight* back, so for the Rook, the Queen and the Princess, and for the King, which loses a single square. Every other move into the past also changes the file, the rank or the timeline, so it can never land on the square where the piece itself was standing. The Bishop, the Knight, the Unicorn and the Dragon are never blocked by their own past.

And this is the part that surprised me. The only advantage of the Rook in a long game was that it could use the whole turn axis, because that is the term $T - 1$ in its formula. It's exactly this term that disappears when the Rook stands still, and standing still is what Rooks usually do.

## 11.2 The formula

Let $q$ be the chance that the piece stood on the same square one turn earlier. I don't know $q$ from geometry, so for now it's just a number between 0 and 1, and I will measure it in real games in Section 14. Let $\overline{K}$ be the average number of turns that the piece could go back on an empty multiverse. With chance $q$ it loses all of them, so

$$\overline{M}^{(q)}(R) = \overline{M}(R) - q\,\overline{K}.$$

The same holds for the Queen and the Princess, and the King loses $q \cdot J_{(-1, 0)}$, which is less than 1. The Knight and the Bishop lose nothing.

Now I can ask how often the Rook has to stand still until it has fewer moves than the Knight. I set the two equal and solve for $q$,

$$\overline{M}(R) - q^*\,\overline{K} = \overline{M}(N)$$

and so

$$q^* = \frac{\overline{M}(R) - \overline{M}(N)}{\overline{K}}.$$

For my standard example ($T = 10$, $L = 5$, $d = 2$) I calculated 24.6 for the Rook, 23.55 for the Knight and 6.6 for the way back, so

$$q^* = \frac{24.6 - 23.55}{6.6} \approx 0.16.$$

If the Rook stood still just 16% of the time, it would already have fewer moves than the Knight. For 15 turns $q^*$ is 0.52, and for 3 timelines and 15 turns it's 0.68.

## 11.3 A Rook that stands still loses for any number of turns

In the box I can say something stronger. If $q = 1$, the Rook loses all of its $T - 1$ moves into the past, and

$$\overline{M}^{(1)}(R) = 14 + (T - 1) + (L - 1) - (T - 1) = L + 13.$$

The number of turns has cancelled out. No matter if the game has 5 turns or 500, a Rook that stands still has $L + 13$ moves. The Knight has $28.75 - 26/L$ moves in the box, as long as there are at least 2 timelines and 3 turns. (The general formula in Section 8 needed 8 timelines for the sliding pieces, but the Knight only makes short jumps, so for it this is already enough.) The Rook has fewer moves than the Knight if

$$L + 13 < 28.75 - \frac{26}{L}.$$

I multiply by $L$, which is positive, and move everything to one side,

$$L^2 - 15.75L + 26 < 0.$$

The solutions of $L^2 - 15.75L + 26 = 0$ are

$$L = \frac{15.75 \pm \sqrt{15.75^2 - 4 \cdot 26}}{2} = \frac{15.75 \pm \sqrt{144.06}}{2} \approx \frac{15.75 \pm 12.00}{2},$$

so about 1.87 and 13.88. Between them the expression is negative, and the whole numbers between them are 2 to 13. So in a box with 2 to 13 timelines, a Rook that stood still always has fewer moves than a Knight, however long the game is. In the human games that I will use, no game ended with more than 15 timelines, and 98% ended with at most 6, so this covers practically every human game with more than one timeline.

The case of a *single* timeline is different, and I don't want to hide it. With $L = 1$, the Rook that stands still has 14 moves and the Knight only $5.25 + 2 \cdot 3.25 = 11.75$. So geometry and the Rook's own past alone don't put it below the Knight before the first time travel. If the Rook turns out to be weaker there as well, there has to be another reason.

![**Figure 7.** (a) The average number of moves when the piece stood still with chance $q$, for 12 turns and 5 timelines. The Rook falls below the Knight at 0.35. (b) The value $q^*$ at which the Rook and the Knight are equal in the box, for different numbers of turns and timelines. Between the two lines marked 1, a Rook that always stands still is below the Knight.](figures/fig5_temporal_self_blocking.png)

# 12. All pieces on one scale

Different multiverses have different numbers of boards, so it isn't obvious how to compare "24.6 moves" here with "14 moves" on a normal board. Feys (2026) solves this by asking for a probability. If I choose a random starting square and a random other square, what is the chance that the piece can move between them? For 5D Chess I let the start be one of the squares that can be moved from, and the target any other square of the whole multiverse, so

$$\text{Str}(p) = \frac{\overline{M}(p)}{64\,|S| - 1},$$

where $|S|$ is the number of boards. With one board it's exactly Feys's definition, and the Rook gets $14 / 63 \approx 22.2\%$.

**Table 9.** All pieces on the standard example ($T = 10$, $L = 5$, $d = 2$, 38 boards), when the piece stood still with chance $q$. The last three columns use $q = 0.5$.

| Piece | $q = 0$ | $q = 0.5$ | $q = 1$ | Strength (%) | Compared with a Pawn | Compared with a Bishop |
|:------|:--:|:--:|:--:|:--:|:--:|:--:|
| Pawn (captures) | 2.55 | 2.55 | 2.55 | 0.105 | 1.00 | 0.07 |
| Brawn (captures) | 5.75 | 5.75 | 5.75 | 0.237 | 2.25 | 0.15 |
| Dragon | 9.25 | 9.25 | 9.25 | 0.381 | 3.63 | 0.24 |
| Rook | 24.60 | 21.30 | 18.00 | 0.876 | 8.35 | 0.56 |
| Knight | 23.55 | 23.55 | 23.55 | 0.969 | 9.24 | 0.62 |
| Unicorn | 29.88 | 29.88 | 29.88 | 1.229 | 11.72 | 0.78 |
| Bishop | 38.15 | 38.15 | 38.15 | 1.569 | 14.96 | 1.00 |
| Common King | 38.33 | 37.83 | 37.33 | 1.556 | 14.83 | 0.99 |
| Princess | 62.75 | 59.45 | 56.15 | 2.445 | 23.31 | 1.56 |
| Queen | 101.88 | 98.58 | 95.28 | 4.055 | 38.66 | 2.58 |

There are 2,432 squares on 38 boards, so for example the Knight gets $23.55 / 2431 \approx 0.97\%$. A Knight on a normal board had 8.3%. This doesn't mean that the 5D Knight is weaker. It means that the multiverse is so large that any single piece can only reach a very small part of it.

So this is what geometry predicts for a game with several timelines. The Rook and the Knight are close, with the Rook a little lower once it stands still, the Bishop is far above both, and the Queen is worth about two and a half Bishops. The "compared with a Pawn" column is clearly too high, as nobody would give a Bishop for 15 Pawns, and this is the same problem as in normal chess, where empty boards are too kind to everything that moves far. To find out how much too kind, I need real positions.

# 13. The games

## 13.1 Human games

There is no large public database of 5D Chess games like the one Lichess has for normal chess, so the human games had to be collected from several places. After duplicates were removed and every game was replayed with the rules engine of ftxi (so that illegal or damaged records drop out), 3,997 games were left. They are in two groups, which are very different.

The first group has 855 games from community databases, tournaments, leagues and online events. Most of them come from one public collection (SuZero-5DChess, n.d.), which already contains almost all of the older one called t0database. Both players are named in 91% of these games.

The second group has 3,142 games from the personal archive of one player, mauer01, who recorded their own games between 2021 and 2026 and shared them with me on Discord in December 2026. In 86% of them the opponent has no name. This group is large, but it's mostly one person's chess, and they chose what to record.

When I replayed the positions for this paper, I also found that 30 games in the archive that were labelled as the standard variant are really played on a tiny 5 by 5 board with a King and Brawns. I left them out, so 3,967 human games remain, and 3,911 of them are the variant called Turn Zero, which is the normal starting position of serious 5D Chess. I use only Turn Zero for the piece values. Where a game has both a recorded result and an end that the replay can judge, the two agree in 2,388 games and disagree in one, a game from a live tournament sheet recorded as 0-1 whose last position is a win for White. I kept the recorded result.

## 13.2 Is one player's archive a problem?

It could be. It's a known problem in chess history, for example, that Staunton "liked to record" his wins "more than his losses" (Edwards, n.d.), so his own records make him look better than he was. I checked a few things.

The archive's owner won 64.5% of the decisive games as White and 63.2% as Black. This could mean that they are a strong player, or that they saved more wins than losses, or both, and the data can't separate those. The two numbers are almost the same for both colours though, which is good, because a model can then correct for it with one term per colour.

There are also 1,240 games in the archive with no result. I looked at whether they were lost games that the owner didn't want to save as losses. All of them stop in the middle of a position that could still be played, and they are shorter than the others (10 turns in the middle case, compared with 15). When a game ends without a mate, it's usually the losing player whose turn it is, in about 75% of cases. In the unfinished games it was the owner's turn in 51%. If all of them were hidden losses, it should be near 75%, and if all were wins, near 25%. So it looks like a mix of lost and simply abandoned games. Among the games that ended without a mate but do have a result, 97 were wins of the owner and only 15 were losses, so some losses are probably hidden among the unfinished ones.

What saves the analysis is a property of the model that I will use. If games are missing because of their *result*, only the constant term of a logistic model changes, and the effect of each piece stays the same (Prentice & Pyke, 1979). The same is true if they are missing because of the position alone. It only becomes a problem if it depends on both together, for example if the owner left out only those losses where they were a Queen ahead (Bartlett et al., 2015). I can't rule that out completely, so I also fit the two groups separately.

## 13.3 Engine games

The engine games come from Kairos, the strongest open-source 5D Chess engine that I know of. Its author, Jesse Sissala (FirePlank), published all of the test games it played against other versions of itself, 927 matches and 6,853,649 games (Sissala, 2026b), and pointed me to them on Discord in December 2026. Many of them are copies of each other or were played by very weak early versions. From 75 of those matches I selected 67,225 different games in four parts.

- 25,000 games of the strongest versions, spread evenly over short and long games and over few and many timelines.
- 16,000 games from four stages of the engine's development, 4,000 each.
- 11,939 games from experiments in which one part of the evaluation was switched off.
- 18,233 games of other variants, including ones with Unicorns, Dragons and Princesses.

(The four parts add up to more than 67,225, because some games are in two of them.) I could replay 64,225 of these games. The other 3,000 are all from one variant that starts with two timelines, and I don't use it here. In the standard variant there are 48,992 games.

Kairos games are useful because there are many of them, and because the engine rarely makes a simple mistake. But they have one serious weakness, which is that Kairos *already has piece values inside it*. If it believes that a Bishop is strong, it will protect its Bishops and play for them, and some of this will come back out when I estimate values from its games. So I can't treat them as an independent truth, and I compare them with the human games wherever I can.

## 13.4 What a position looks like

I replayed all of these games and saved every position at the moment when a player is about to act, 126,956 human positions and 3,985,895 from Kairos. Table 10 describes the standard variant.

**Table 10.** The standard variant in the two collections. The middle value (median) is used where the table says "typical".

| | Human | Kairos |
|:-----------------|:--:|:--:|
| Games | 3,911 | 48,992 |
| Positions | 124,516 | 2,865,779 |
| Typical length of a game, in actions of both players | 38 (community), 25 (archive) | 55 to 57 |
| Games with at least one move between boards | 73% | 96% |
| Typical turn of the first one | 6 | 16 |
| Games that end with a single timeline | 27% | 4% |
| Positions with a single timeline | 69% | 64% |
| Positions with two active timelines | 16% | 15% |
| Positions with three or more | 15% | 21% |
| Positions in check | 11% | 12% |
| Actions that capture something | 27% | 33% |

For me, the most surprising line is that about two thirds of all positions have just one timeline. Most games do branch at some point, but when they do, they are often close to the end. The strategy guide says the same thing in words, that "many games take place on just one timeline for most of the game" (Tones, n.d.). It also means that the multiverses from the geometry part, with 5 timelines of equal importance, are real but not typical.

Another detail is that 55% of the moves between boards in human games capture something, while only 25% of the normal actions do. Players don't travel in time to get a better square. They mostly do it to hit something.

# 14. What real boards leave of the geometry

## 14.1 How I measured it

For every position I took each piece that the player could move, and I counted three numbers.

1. How many moves it would have from its square if all other pieces disappeared, but the boards stayed as they are. This is the mobility from Sections 4 to 7, only now with the true shape of the multiverse and the true square.
2. Whether the same piece stood on the same square one turn earlier. This gives $q$.
3. How many moves it actually has on the real boards, with all of the other pieces on them. I didn't remove moves that would leave a King in check, so these are the moves that the piece *could* make, not all of them legal.

I did this for all of the human games in the standard variant, which is 870,432 pieces to count, and for 6,250 games of the strongest Kairos versions, which is another 3,053,687.

## 14.2 Almost nothing is left of the Rook

**Table 11.** Average moves of a piece on empty boards and on real boards, over all counted pieces, so a long game counts more than a short one. "Stood still" is the measured $q$.

| | Piece | Empty boards | Lost to its own past | Real boards | Kept | Stood still ($q$) |
|:--|:--|:--:|:--:|:--:|:--:|:--:|
| Human | Rook | 23.04 | 7.84 | 2.94 | 13% | 95.2% |
| | Bishop | 20.58 | 0 | 6.43 | 31% | 92.2% |
| | Knight | 11.95 | 0 | 7.14 | 60% | 89.4% |
| | King | 18.04 | under 1 | 6.91 | 38% | 93.2% |
| | Queen | 53.99 | 4.16 | 18.29 | 34% | 78.4% |
| Kairos | Rook | 24.42 | 8.67 | 4.13 | 17% | 93.3% |
| | Bishop | 22.04 | 0 | 8.15 | 37% | 90.3% |
| | Knight | 14.40 | 0 | 9.81 | 68% | 87.1% |
| | King | 18.10 | under 1 | 8.21 | 45% | 91.2% |
| | Queen | 59.31 | 6.44 | 21.82 | 37% | 83.0% |

On empty boards of the real shape, the Rook has more moves than the Bishop and almost twice as many as the Knight. This is because most positions have only one timeline, and there the geometry still favours the Rook. On the real boards the order is completely different. In human games the Rook has 2.9 moves, the Bishop 6.4, the Knight 7.1 and the Queen 18.3. The order Rook, Bishop, Knight is the same in the Kairos games, and when I drew random samples of whole games 1,000 times, it came out the same way every single time. (The samples are of games and not of positions, since positions from one game are not independent of each other.)

![**Figure 8.** From empty boards to real ones. The blue dot is the average number of moves on empty boards, the green diamond is what remains after the piece's own past copies block it, and the orange square is the real number.](figures/fig_mobility_reduction.png)

Now I can also fill in the number I left open in Section 11. A Rook stood still on the previous turn in 95% of human positions and in 93% of Kairos positions. Every value of $q^*$ that I calculated for multiverses with several timelines was well below that (0.16, 0.52 and 0.68). So the Rook's own past isn't a rare accident. It's the normal situation, and the straight way back in time was open for a Rook in only 5% of human positions.

How much of the loss does this explain? In human games the Rook falls from 23.04 to 2.94 moves, which is a loss of 20.10. Its own past takes 7.84 of them, so

$$\frac{7.84}{20.10} \approx 39\%,$$

and in the Kairos games it's $8.67 / (24.42 - 4.13) \approx 43\%$. The remaining 60% or so are blocked by other pieces. I didn't count which ones, but anyone who has looked at the starting position can guess, since a Rook in the corner with a Pawn in front of it and a Knight beside it can't go anywhere.

Long games have more positions and so count more in Table 11. Giving each game equal total piece weight (weighting every row by 1 over that game's piece observations) barely changes the shares, as in human games the Rook keeps 11%, the Bishop 31% and the Knight 59%, and in the Kairos games 16%, 36% and 68%. Taking the ratio of equal-game means instead pushes the human Rook down further to 10% (2.0 moves on average when each game counts equally, against 6.1 for the Bishop and 6.7 for the Knight, and 16% or 3.8 moves in Kairos), because shorter games leave the Rook shut in even more.

Most of the human games, 3,112 of the 3,911, come from one player's archive (Section 13.1), so I also looked at the other 799 on their own. There the Rook has 3.3 moves, the Bishop 6.9, the Knight 8.5 and the Queen 19.5, against 2.8, 6.3, 6.7 and 17.9 in the archive. The Rook keeps 14% of its empty-board moves in the first group and 12% in the second, so the order doesn't come from one player.

The Knight keeps the most, as it jumps over everything and loses a move only when the target square itself has a piece of its own colour. This is the same reason as in normal chess, but here it's stronger, since in 5D Chess even the empty-looking direction into the past is full of a player's own old pieces.

## 14.3 The Rook wakes up late

The averages hide one thing that players know well. The strategy guide says that Rooks "are difficult to use in the early game, but in the late game they can become extremely valuable" (Tones, n.d.). Figure 9 shows the same numbers for different parts of the game.

![**Figure 9.** Moves on real boards at different stages of the game. All three pieces gain, but the Rook starts almost at zero.](figures/fig_mobility_by_turn.png)

In the first 5 turns of a human game a Rook has 1.4 moves, and after turn 20 it has 7.7, more than five times as many. The Knight goes from 5.7 to 11.0, which is about twice as many. There are two reasons behind this. The board empties, and the Rook also moves more often, since the share of Rooks that stood still drops from 99% to 82%, so its way into the past is open in 18% of cases instead of 1%. But even after turn 20 the Rook is still behind both of the others.

So geometry alone gets the direction wrong for the typical position, and geometry together with the pieces on the board gets a very clear order. The next question is whether having more moves really means being worth more.

# 15. From results to values

## 15.1 The idea

If a Knight is worth something, then players who are a Knight ahead should win more often than players who aren't. I can look at many positions where somebody is a Knight ahead and see how often that side won in the end. The problem is that they are rarely *only* a Knight ahead. They may also be a Pawn behind, or the other player may have a timeline advantage. A regression is a way to separate those effects from each other, and it looks for one number per piece that explains all of the results together as well as possible.

Let $D_N$ be the number of White Knights minus the number of Black Knights, and the same for the other pieces. I assume that the chance that White wins is

$$P(\text{White wins}) = \frac{1}{1 + e^{-z}},$$

$$z = \beta_0 + \beta_P D_P + \beta_N D_N + \beta_B D_B + \beta_R D_R + \beta_Q D_Q + \dots$$

This is called logistic regression. The number $z$ can be anything from very negative to very positive, and the formula turns it into a chance between 0 and 1. If $z = 0$, the chance is 50%. Each $\beta$ says how much one extra piece of that kind moves $z$, and the computer chooses the $\beta$ values that make the real results as likely as possible.

There is another way to read it. If I solve for $z$, I get

$$z = \ln\frac{P}{1 - P},$$

so $z$ is the logarithm of the odds. One extra Knight adds $\beta_N$ to $z$, which means that it multiplies the odds by $e^{\beta_N}$. For example, with $\beta_N = 0.208$ the odds are multiplied by $e^{0.208} \approx 1.23$, so a position with equal chances becomes $1.23 / 2.23 \approx 55\%$ for the side with the extra Knight.

The value of a piece in Pawns is then simply how many times stronger its effect is than the effect of a Pawn,

$$v_N = \frac{\beta_N}{\beta_P}.$$

This is the same idea as in Pav (2025) for normal chess. What is new here is everything that comes with having more than one board.

## 15.2 What does a piece more mean with several boards?

With one board I just count. With several boards it isn't clear, because a timeline that branches copies almost all of the pieces, and a Bishop that exists once on five boards looks like five Bishops. I tried nine ways of counting, each using only the last board of every timeline, as pieces in the past can't move.

1. **Active sum.** Add up the differences over all active timelines.
2. **Total sum.** Add up over all timelines, also the inactive ones.
3. **Average per board.** The active sum divided by the number of active timelines, so that a Bishop on five copied boards counts as one.
4. **Split.** The active sum and the inactive sum as two separate terms, so the model itself can decide how much an inactive piece is worth.
5. **Average and worst board.** The average, and also the material balance on the worst board of each player and how different the boards are. The reason is that one mate on one board ends the game, so the weakest board could matter more than the sum.
6. **Active sum and worst board.** The same extra terms added to the first way.
7. **Fractal's weights.** The active sum multiplied by 1, $\frac{1}{2}$, $\frac{1}{3.5}$, $\frac{1}{6.5}$ or $\frac{1}{12}$ for 1, 2, 3 to 4, 5 to 8 and 9 or more active timelines. These are the starting weights of the engine Fractal, one over the usual number of timelines in each group, so they come close to an average per board (Silicon-Spider, 2026).
8. **Sum with weights per number of timelines.** The active sum, but every piece gets its own weight for positions with one, two, and three or more active timelines, which the data chooses.
9. **Average with weights per number of timelines.** The same with the average per board.

For the balance on one board I need some values before I have any, so there I used the tuned Kairos ratios from Table 2 as a provisional choice.

## 15.3 What else goes into the model

A few other things affect who wins, and if I leave them out, the pieces get blamed or praised for them. I add the timeline advantage (the number of timelines created by Black minus the number created by White, so it's positive when White has the advantage), an extra term for when the lead is so large that timelines become inactive, the difference in Kings on active and inactive boards, and whose turn it is. For the human archive I add one term for games where its owner played White and one where they played Black.

## 15.4 Which positions

Not every position is a good test of material. If I'm about to recapture a Queen, I'm a Queen behind for one moment, and it means nothing. Pav (2025) handles this by using only positions where the next move isn't a capture. In his results for normal chess this makes every piece look between 11% and 21% more valuable compared with a Pawn (the Queen goes from 7.97 to 9.62), and looking one move further ahead changes almost nothing.

I do the 5D version of the same. I only use positions where the player to move is not in check, and where their action captures nothing on any board. For the check I used the rules engine, which lets the player pass on every active board and then looks whether a King could be captured. I also leave out the first turn and, for Kairos, the moves from the opening book. I decided on this filter before I ran any fits, and then I checked how much the results depend on it.

## 15.5 Long games shouldn't count more

The positions of one game all have the same result. If a game has 100 positions, it's still only one win, and it doesn't give 100 times as much information as a game with one position. There are two separate problems here.

The first one is that long games would have a larger influence on the values than short ones, and long games are special (they are the ones where nobody managed to mate early). So I give each position of game $g$ the weight $1 / n_g$, where $n_g$ is how many positions of that game are used. Every game then has a total weight of 1. For example, a game with 4 positions gives each of them $\frac{1}{4}$, and a game with 50 gives each $\frac{1}{50}$. This method comes from medical statistics, where it's used when patients have different numbers of measurements (Williamson et al., 2003).

The second one is the margin of error. If the computer thinks that all positions are independent, it reports an error that is far too small. So I calculate it with whole games as the unit, by first adding up the errors inside each game and then looking at how much the games differ from each other. For Kairos I go one step further and use whole *openings* as the unit, because the same opening positions are used again and again in its test matches, and two games from the same opening are not really independent either.

## 15.6 The margin of error of a ratio

The value of a piece is a fraction, $v = \beta_R / \beta_P$, and both parts have an error. If the bottom part could be close to 0, the fraction could be almost anything, so I can't just take the error of the top part. Fieller's method (Beyene & Moineddin, 2005) handles this by asking a different question. For which values $v$ is the difference $\beta_R - v\beta_P$ so close to 0 that it could be chance? The variance of this difference is

$$V_{RR} - 2v V_{RP} + v^2 V_{PP},$$

where $V_{RR}$ and $V_{PP}$ are the squared errors of the two coefficients and $V_{RP}$ says how much they move together. So with 95% confidence all $v$ are allowed for which

$$(\beta_R - v\beta_P)^2 \le 1.96^2\,(V_{RR} - 2vV_{RP} + v^2V_{PP}).$$

This is a quadratic inequality in $v$, $a v^2 - 2hv + c \le 0$, with

$$a = \beta_P^2 - 1.96^2 V_{PP},$$

$$h = \beta_R\beta_P - 1.96^2 V_{RP},$$

$$c = \beta_R^2 - 1.96^2 V_{RR}.$$

I'll show it with the real numbers for the Rook from the main result below, $\beta_R = 0.13303$, $\beta_P = 0.09851$, $V_{RR} = 0.00096067$, $V_{PP} = 0.00014785$ and $V_{RP} = 0.00004544$. They give $a \approx 0.009135$, $h \approx 0.012930$ and $c \approx 0.014007$, so

$$v = \frac{h \pm \sqrt{h^2 - ac}}{a} = \frac{0.012930 \pm 0.006263}{0.009135},$$

which is 0.73 and 2.10. The estimate itself is $0.13303 / 0.09851 \approx 1.35$. The interval isn't symmetrical around it, and this is correct, because an uncertain Pawn makes large values more possible than small ones. If $a$ is negative, the Pawn itself is so uncertain that no interval exists, and then I say that the value is unknown.

# 16. Results

## 16.1 With all positions, material says very little

I start with the model on all positions, with any number of timelines.

**Table 12.** The model on all positions of the standard variant. The numbers are the $\beta$ values, with their standard error in brackets. Human: 2,605 games, 56,389 positions. Kairos (strongest versions): 24,998 games, 774,379 positions.

| | Human | Kairos |
|:-------------|:--:|:--:|
| Pawn | 0.146 (0.032) | 0.116 (0.008) |
| Knight | −0.044 (0.042) | 0.043 (0.017) |
| Bishop | −0.142 (0.046) | 0.055 (0.025) |
| Rook | 0.058 (0.070) | 0.022 (0.042) |
| Queen | −0.227 (0.056) | 0.140 (0.047) |
| Timeline advantage | 0.503 (0.057) | 0.327 (0.041) |
| Extra King on an active board | −0.283 (0.325) | −0.341 (0.126) |
| Extra King on an inactive board | −0.127 (0.422) | −0.312 (0.108) |
| White is to move | 0.124 (0.008) | 0.137 (0.007) |

This isn't what I expected to see. In the human games a Queen more goes together with a *lower* chance of winning, and in the Kairos games a Queen is worth just over one Pawn. If I believed these numbers, I would have to say that material doesn't matter in 5D Chess.

I don't think it's the right reading. A likely explanation is that in 5D Chess strong attacks are often paid for with material. A player sends the Queen to the past to open the enemy King, loses the Queen there, and mates a few moves later. In the data this looks like a player who is a Queen behind and wins. The model sees the sacrifice and the win, but it doesn't see the attack, so it blames the Queen. In normal chess sacrifices exist too, but they are rare enough not to change the average. A regression like this one can't separate "the Queen isn't worth much" from "people give up a Queen when they are already winning", and only an experiment can.

Even so, the data can say something about how to count material over several boards.

**Table 13.** How well different ways of counting predict the results of games that the model hasn't seen. In the row of the active sum the number is its log-loss, where lower is better and 0.6931 means pure guessing. Every other number is the difference from the active sum in the same column, with its standard error in brackets, clustered by game for the human games and by opening for Kairos. The last two columns leave out the end of every game, the same parts as in Section 16.6.

| Way of counting | Human | Kairos | Human, without the last 4 actions | Kairos, without the last 10 actions |
|:-----------------|:--:|:--:|:--:|:--:|
| Only who is more likely to win in general | +0.0286 (0.0043) | +0.0107 (0.0017) | +0.0224 (0.0043) | +0.0036 (0.0015) |
| No material, all the other terms | +0.0051 (0.0013) | +0.0055 (0.0011) | +0.0018 (0.0010) | +0.0014 (0.0011) |
| Active sum | **0.6608** | **0.6800** | **0.6670** | **0.6871** |
| Total sum | −0.0002 (0.0002) | −0.0001 (0.0002) | −0.0003 (0.0002) | +0.0001 (0.0001) |
| Average per board | +0.0018 (0.0007) | +0.0010 (0.0007) | +0.0010 (0.0005) | −0.0014 (0.0010) |
| Split | −0.0001 (0.0005) | −0.0010 (0.0008) | +0.0003 (0.0007) | −0.0003 (0.0008) |
| Average and worst board | +0.0018 (0.0007) | +0.0011 (0.0008) | +0.0009 (0.0006) | −0.0014 (0.0012) |
| Active sum and worst board | −0.0012 (0.0006) | −0.0005 (0.0005) | −0.0014 (0.0006) | −0.0014 (0.0008) |
| Fractal's weights | +0.0019 (0.0007) | +0.0010 (0.0007) | +0.0010 (0.0006) | −0.0014 (0.0010) |
| Sum, weights per number of timelines | −0.0036 (0.0010) | −0.0034 (0.0007) | −0.0022 (0.0008) | −0.0035 (0.0013) |
| Average, weights per number of timelines | −0.0038 (0.0010) | −0.0033 (0.0007) | −0.0022 (0.0008) | −0.0038 (0.0013) |

To get these numbers I divided the games into five parts, fitted the model on four of them and tested it on the fifth, and I did this five times so that every game was tested once. Positions from the same game (or from the same opening for Kairos) are never in both parts, because then the model could recognise the game instead of learning anything.

On all positions, the average per board is worse than the sum in the human games, by 0.0018 with a standard error of 0.0007. In the Kairos games it's worse by 0.0010, but with errors clustered by opening that is only 1.4 standard errors. It would be tempting to conclude from the first column that a Bishop on five boards really counts for more than a Bishop on one, but the last two columns don't support that. Without the end of the games the lead of the sum shrinks in the human games to 0.0010 (0.0005), and in the Kairos games the average comes out ahead by 0.0014, although with a standard error of 0.0010 that isn't clear either. The end of the game is the same part that distorts the value of a timeline advantage (Section 16.6), where losing players escape into the past and leave timelines behind. Leaving out the end uses the future, though, and Section 16.6 shows that this alone can turn a result around. So I also compared the ways of counting on positions at fixed actions, which use only the past. There the sum beats the average in the Kairos games, by 0.0026 with a standard error of 0.0005, and the average wins only when I keep just the positions more than 10 actions before the end, by 0.0008 (0.0003). The lead of the sum is real as a prediction, but it comes from the positions close to the end, where the escapes are, so it says little about what a piece is worth.

The bottom two rows matter more. If every piece gets its own weight for one, two, and three or more timelines, the prediction improves by 0.002 to 0.004 in all four columns, by at least 2.7 standard errors and more than any other change in the table, and then the sum and the average are equally good. At fixed actions the gain is 0.004 for the sum and 0.005 for the average. This isn't a coincidence. With one timeline the two are the same thing, with two they differ only by a factor of 2 that the weights absorb, and only the few positions with three or more timelines can tell them apart. So the real question isn't how to add up, but how quickly the weight of a piece falls when there are more timelines. Section 16.5 shows the answer from the regression. Splitting active and inactive boards and adding the worst board help a little in some columns, but less than the weights per number of timelines.

The engine Fractal counts material in exactly this way, as an average per board with a weight for each number of timelines (Silicon-Spider, 2026). Its author's reason isn't about prediction, though. A sum rewards a side that is ahead for branching, because a new timeline copies a board on which that side is already winning, so an engine that adds up could travel only to count its advantage twice. This is an argument about what a search does with a number, and no fit to finished games can test it. Only games can, and Section 17.10 lets a Kairos with averaged material play the normal one. The same distinction is known from neural networks that combine a changing number of parts, where a sum keeps the full count and a mean "captures the distribution (proportions) of elements" but not the count itself (Xu et al., 2019). A weight for each number of timelines gives the mean that count back.

What a regression can't do is tell whether a piece on one of five boards is *really* worth less, or only looks so because of who chose to give it up. That needs an experiment in which one piece is taken from one of the boards and nothing else changes. If material simply adds up, the cost of that piece shouldn't depend on how many boards there are. I did this experiment, and the cost falls when there are more timelines, although how fast depends on how it is measured (Sections 17.9 and 19.3).

Table 13 also shows how hard it is to predict a 5D game at all. The best model is only a little better than guessing.

## 16.2 With one timeline, the pieces get sensible values

There is one kind of position where most of the problem disappears. Before the first branch there is only one timeline, so there is nothing to add up, no timeline advantage and no second King. Those are also two thirds of all positions. I fitted the model on them alone, and to get as much data as possible I used all of the standard Kairos games and not only the strongest ones, which gives 47,681 games and 1,072,451 positions.

I have to be open about one thing here. I had planned to fit the positions with one timeline separately, but only as a check. They became the main result of this section after I had seen that the model with all positions doesn't work. If someone looks at several models and then picks the one that makes sense, its $p$-values look better than they are. This is one more reason why I don't want to rely on the regression alone, and why Section 17 takes a different way.

So I tested the same model on games it had never seen. The 75 matches contain many more games than I used, so I removed every game used so far, applied the same selection rules to the 379,518 games that were left, and fixed the tests before fitting anything. On the 46,530 new games the Rook is again below the Bishop ($p$ = 0.0004 after Holm's correction) and below the Knight ($p$ = 0.003), and it's worth 0.65 of a Bishop (0.48 to 0.82). The Knight is worth 0.92 and the Queen 2.69. So the order of Table 14 doesn't depend on my having chosen the model after seeing the first sample. This isn't an independent replication, though. The new games come from the same 66 matches of the standard variant, and 99.7% of them start from an opening that was already in the first sample. The sizes move, though. The Knight, the Bishop and the Rook all have clearly larger coefficients in the new games, while the Pawn stays the same, and in Bishops the Rook and the Knight come closer to what the games with a missing piece give in Section 17. The new games were picked after the best ones had been taken, so their searches are slightly shallower, and this may be part of the reason. So I trust the order more than the exact values.

**Table 14.** Piece values in positions with one timeline, with 95% intervals.

| Piece | Kairos $\beta$ | Kairos, in Pawns | Kairos, in Bishops | Human, in Pawns |
|:--|:--:|:--:|:--:|:--:|
| Pawn | 0.099 (0.012) | 1 | 0.38 (0.28 to 0.49) | 1 |
| Rook | 0.133 (0.031) | 1.35 (0.73 to 2.10) | 0.51 (0.30 to 0.72) | 1.73 (0.41 to 4.62) |
| Knight | 0.208 (0.022) | 2.11 (1.62 to 2.81) | 0.80 (0.67 to 0.94) | 0.70 (−0.13 to 1.85) |
| Bishop | 0.261 (0.024) | 2.65 (2.05 to 3.53) | 1 | 1.17 (0.33 to 2.74) |
| Queen | 0.740 (0.076) | 7.52 (5.55 to 10.39) | 2.84 (2.25 to 3.55) | 0.75 (−1.09 to 2.84) |

![**Figure 10.** Piece values in positions with one timeline. The lines are 95% intervals and the diamonds are the usual values of normal chess.](figures/fig_piece_values.png)

Now the Kairos numbers look like piece values. The Knight and the Bishop are a little below their normal value of 3, and the Queen isn't far from 9. One piece stands out completely, and it's the Rook. In normal chess it's worth 5 Pawns, and here it's 1.35, with even the upper end of the interval at 2.1.

To see whether the Rook is really below the other two, I can't just compare the intervals, because the errors of the pieces are connected. I have to test the differences directly.

- Rook minus Bishop is $-0.128$ with a standard error of $0.029$. That is 4.4 standard errors from zero, and the chance of seeing something like this by accident is about 1 in 80,000.
- Rook minus Knight is $-0.075$ with a standard error of $0.030$, so 2.5 standard errors, with a chance of about 1 in 80 ($p = 0.013$).
- Bishop minus Knight is $0.053$ with a standard error of $0.019$, so 2.8 standard errors ($p = 0.006$).

So I'm confident that in these games a Rook is worth less than a Bishop. That it's also worth less than a Knight is likely, but this data alone doesn't prove it, and if I split the games into two halves, each half is only borderline ($p = 0.09$ and $p = 0.03$). I come back to it in Section 17.4. It's worth saying that the engine's own weights have the Rook *above* the Knight. So at least on this point, the games don't just repeat what Kairos believes.

In the human games all of the intervals are so wide that they say almost nothing. The Rook even comes out highest there, but the difference from the Knight is 1.4 standard errors, which is nothing unusual. 2,600 games are simply not enough for this method. I'd need about as many games as I have from Kairos to get the same precision, and as far as I know nobody has collected that many human games.

## 16.3 Does the answer depend on my choices?

I made several decisions, and another person could have made different ones. Table 15 shows what happens if I change them one at a time, always for positions with one timeline in the games of the strongest Kairos versions.

**Table 15.** Values in Pawns with one timeline when one decision is changed.

| What I changed | Positions | Knight | Bishop | Rook | Queen | Rook / Bishop |
|:------------------|:--:|:--:|:--:|:--:|:--:|:--:|
| Nothing (as above, strongest versions only) | 577,429 | 2.21 | 2.94 | 1.57 | 7.95 | 0.54 |
| No filter at all | 810,030 | 1.48 | 2.03 | 0.98 | 4.57 | 0.48 |
| No capture in the next two actions | 457,927 | 2.62 | 3.51 | 2.14 | 9.97 | 0.61 |
| Without the last 4 actions of the game | 572,981 | 2.41 | 3.18 | 1.84 | 8.89 | 0.58 |
| Without the last 10 actions | 559,998 | 2.69 | 3.54 | 2.17 | 10.26 | 0.61 |
| Only from turn 5 | 547,076 | 2.16 | 2.88 | 1.52 | 7.92 | 0.53 |
| Every position counts the same | 577,429 | 3.05 | 3.97 | 2.74 | 11.03 | 0.69 |

The order Rook, Knight, Bishop, Queen is the same in all seven rows, which is reassuring. But the size of the numbers changes a lot. The filter for captures has a much stronger effect than in normal chess, since without it the Queen falls from 8 to 4.6, while Pav found a change of about 20%. And unlike in his data, a second action without captures makes a further difference. I think this is because 5D Chess is more tactical, and more positions are in the middle of something.

If every position counts the same, and not every game, all of the pieces get more valuable compared with the Pawn. This means that material matters more in long games than in short ones, which fits with the next result.

So I trust the order much more than the exact values. If somebody asks what a Queen is worth in Pawns on one timeline, a fair answer from this data is "somewhere between 5 and 12".

## 16.4 The Rook and the length of the game

Section 14 showed that the Rook gets its moves late. Does its value also come late? I split the positions by the turn.

**Table 16.** Values in Pawns with one timeline at different stages, all standard Kairos games, with 95% intervals.

| Turn | Games | Knight | Bishop | Rook | Queen |
|:--|:--:|:--:|:--:|:--:|:--:|
| 2 to 10 | 47,663 | 2.5 (0.9 to 16.9) | 3.4 (1.4 to 24.6) | 1.9 (−2.5 to 20.9) | 6.9 (−0.6 to 57.5) |
| 11 to 20 | 41,676 | 1.7 (1.2 to 2.4) | 2.2 (1.6 to 3.1) | 0.3 (−0.5 to 1.2) | 6.8 (4.8 to 9.8) |
| 21 and later | 18,160 | 1.8 (1.5 to 2.1) | 2.2 (1.9 to 2.6) | 1.0 (0.8 to 1.3) | 5.7 (4.9 to 6.6) |

In the opening it's impossible to say anything about the Rook and the Queen, as somebody is a Rook ahead in only about 1% of these positions, and a Queen ahead in another 1%. After that the Rook goes from 0.3 to 1.0 Pawns, while the other pieces hardly change. At the same time the $\beta$ of every piece grows, which means that being a piece ahead decides more games when the game is long. So I let all five pieces change with the turn in one model. In 10 turns the Rook gains $0.319$, the Bishop $0.286$, the Knight $0.226$ and the Pawn $0.071$. The Rook starts from the lowest point ($0.069$ at turn 15, against $0.257$ for the Bishop), so in proportion it grows by far the most. But the difference from the gain of the Bishop is too small to be sure about ($p = 0.48$), and from the Knight it's borderline ($p = 0.04$).

So the players are right that Rooks become better with time, although the other pieces do too. And even after turn 20, a Rook is worth about half a Bishop, and at this stage the difference between the Rook and the Knight is also clear (5.2 standard errors).

## 16.5 With more timelines, material fades

**Table 17.** The same model for different numbers of active timelines, strongest Kairos versions. Numbers are $\beta$ values with standard errors.

| | 1 timeline | 2 timelines | 3 or more |
|:------|:--:|:--:|:--:|
| Games | 23,964 | 17,176 | 17,589 |
| Pawn | 0.106 (0.017) | 0.152 (0.008) | 0.098 (0.006) |
| Knight | 0.235 (0.031) | 0.074 (0.015) | 0.006 (0.010) |
| Bishop | 0.312 (0.037) | 0.106 (0.016) | 0.034 (0.012) |
| Rook | 0.167 (0.042) | 0.051 (0.018) | 0.003 (0.021) |
| Queen | 0.845 (0.114) | 0.147 (0.029) | 0.238 (0.024) |
| Timeline advantage | (none) | −0.236 (0.021) | 1.699 (0.054) |

With every step to more timelines, the pieces lose weight. A Bishop goes from 0.312 to 0.106 and then to 0.034, so with three or more timelines an extra Bishop hardly moves the result at all. The Pawn is the only one that stays about the same. Partly this is the sacrifice problem from before, because the positions after a branch are exactly the ones where somebody has just attacked. And partly it could be real, since with many boards there are so many ways to give mate that one piece more or less on one of them doesn't decide much.

The experiment of Section 17.9 separates the two. There a piece taken from one board of the middle game costs about a third as much with two timelines as with one, the same factor as in Table 17, so the first step down is real. On new positions chosen by one rule the first step was smaller, a half (Section 19.3), and part of every such fall comes from the scale (Section 17.9). With three or more timelines the regression falls much further than the experiment. In the regression the Bishop loses a factor of 9 from one timeline, the Knight 39 and the Rook 56, while in the experiment the factors are about 4.5, 3.4 and 5. Both use the same log-odds scale, so most of that extra fall comes from the way the positions were chosen by the players, which fits the sacrifices and the escapes at the end of games.

The geometry from Section 5 predicted the opposite for the Bishop and the Knight. They should gain the most from extra timelines, and as a number of moves they do. In the regression what they gain in moves they don't gain in value. The experiment shows a little of it for the Knight, which costs 0.94 of a Bishop with one timeline and 1.23 with three or more (Section 17.9), and it's the Knight's moves to other boards that grow the most.

## 16.6 The strange value of a timeline

The last line of Table 17 makes no sense at first. With two timelines, having the advantage is slightly *bad*, and with three or more it's worth 17 Pawns. A real value wouldn't jump like this.

I looked for the reason by asking a simpler question, namely who creates the new timelines.

![**Figure 11.** New timelines that were created by the player who later lost, depending on how far the end of the game was. If there was no connection, it would be 50% everywhere.](figures/fig_who_branches.png)

The *first* new timeline of a game was created by the later winner in 61% of the Kairos games and in 62% of the human ones. This fits the advice of the strategy guide to only travel when it works. A player travels first because they have seen something, so right after it, the player *without* the timeline advantage is often the one who is winning. That can explain the negative number for two timelines in the Kairos games. In the human games the same number isn't negative (0.141 with a standard error of 0.079), so there the effect is weaker or something else works against it.

Near the end, it's the other way around. Among new timelines that appear 3 or 4 actions before the end, 77% in the Kairos games and 70% in the human games were made by the player who lost. The reason is in the rules. When a King is about to be captured and no normal move helps, a player can still send a piece into the past, which moves the Present back and gains some time. Each of these escapes creates a timeline. So the losing player ends up with more created timelines, and the winner ends up with a "timeline advantage" that they never had to fight for. If this is right, the advantage didn't cause the win, but the coming loss caused the advantage.

My first test of this explanation was to remove the end of every game, since the effect should vanish then.

**Table 18.** The effect of one timeline of advantage when the last actions of each game are left out. Standard errors are in brackets. The human games are too few for the last two rows.

| Left out | Kairos, all positions | Kairos, three or more timelines | Human, all positions | Human, three or more timelines |
|:--|:--:|:--:|:--:|:--:|
| Nothing | 0.327 (0.041) | 1.699 (0.054) | 0.503 (0.057) | 1.905 (0.134) |
| Last 4 actions | −0.055 (0.044) | 0.579 (0.051) | 0.285 (0.070) | 0.997 (0.179) |
| Last 10 actions | −0.387 (0.055) | −0.254 (0.078) | | |
| Last 20 actions | −0.232 (0.061) | −0.239 (0.114) | | |

In the Kairos games it doesn't only vanish, it changes its sign. In the human games the effect falls to about half when only the last 4 actions are removed, but it stays clearly above zero. This looks as if the end of the game explained all of the advantage for the engine, but the test has a flaw. Which positions are among the last 10 depends on when the game ended, and nobody knows that during the game. So I repeated the check in a way that uses only the past. I took every game that was still running at a fixed action, for example the 40th, and fitted the same model on its position at that action. A position is in the data only because its game had reached that action, which anybody can see at the time.

**Table 19.** The effect of one timeline of advantage in positions at a fixed action of games that were still running, with standard errors in brackets. "All of them together" pools the actions, with every game weighted equally. The last row keeps only those of the same positions that were more than 10 actions before the end, which again uses the future. The human row "all together" also includes the 10th action. Empty cells have too few games. Unlike Tables 17 and 18, the positions are taken as they are, without the filter of Section 15.4, because with it too few games remain at a single action and some fits don't converge.

| Position | Kairos, all | Kairos, two timelines | Kairos, three or more | Human, all | Human, three or more |
|:--|:--:|:--:|:--:|:--:|:--:|
| Action 20 | −0.204 (0.092) | −0.499 (0.117) | 1.329 (0.263) | 0.364 (0.114) | 1.174 (0.343) |
| Action 30 | −0.012 (0.047) | −0.233 (0.052) | 0.853 (0.104) | 0.958 (0.126) | 1.481 (0.258) |
| Action 40 | 0.208 (0.030) | −0.008 (0.035) | 0.985 (0.067) | 0.390 (0.144) | 1.089 (0.308) |
| Action 50 | 0.453 (0.030) | 0.181 (0.035) | 1.047 (0.065) | | |
| Action 60 | 0.650 (0.033) | 0.332 (0.043) | 1.106 (0.063) | | |
| All of them together | 0.266 (0.025) | −0.109 (0.022) | 1.098 (0.041) | 0.382 (0.065) | 1.284 (0.180) |
| The same, only more than 10 actions before the end | −0.322 (0.032) | −0.230 (0.027) | −0.440 (0.076) | | |

With only the past, the change of sign disappears. With three or more timelines the advantage predicts the winner at every fixed action, by about 1.1 in log-odds for Kairos and 1.3 for people. That is less than the 1.7 of Table 17, but the difference comes from the filter and not from fixing the action. With the filter kept, the Kairos games with three or more timelines give between 1.5 and 1.8 at every action where the fit converges, about the same as Table 17. Either way it's far from the −0.25 of Table 18. The last row shows where the change of sign came from. Among the very same positions, keeping only those more than 10 actions before the end turns 1.1 into −0.44. A player who had made more timelines and still lasted another 10 actions had usually escaped successfully, so leaving out the end of the game picks exactly the escapes that worked.

With two timelines Kairos shows both halves of Figure 11. At the 20th action the side that made the new timeline is ahead (−0.50), at the 40th it makes no difference, and at the 60th the other side is ahead (0.33).

This still doesn't show that a timeline is valuable. Positions with three or more timelines are close to the end even at a fixed action, with a median of 7 actions left in the Kairos games, and the advantage predicts the most right after a new timeline has appeared. When the last new timeline was made 1 to 4 actions earlier, the effect is 1.13 (0.04), and when it is 5 to 9 actions old it is 0.62 (0.10), with 0.64 (0.24) at 10 or more, again without the filter. That is how an escape would look. A player who has just run into the past is in trouble, so the other side's timeline advantage is a sign of a win that is coming anyway. The 0.6 that remains after 5 actions could be a real value, or the same trouble seen a little later, and results alone can't tell these apart.

So I can't conclude that a timeline advantage is worthless, and I can't give it a value either. Strong players are sure that it matters, and both engines agree with them. What I can conclude is that nobody should read its value from a regression on finished games. With all positions the number depends on how close to the end they are, and leaving out the end changes its sign through the games it selects. This could also affect the engines, since their weights were fitted to results in a similar way, and it's one possible reason why they found such large values.

## 16.7 Extra Kings

An extra King on an active board has a negative effect in the Kairos games, $-0.341$ with a standard error of $0.126$, which is about $-2.9$ Pawns (from $-5.2$ to $-0.8$). It stays significant ($p = 0.01$) after a correction for testing five things at once. So the authors of MageAI-5D and cwmtt were right that one more King is a weakness, although their $-6$ and $-7$ look too strong. In the human games the sign is the same, but the error is larger than the effect. I'd be careful with this one as well, because extra Kings on the board also come from late escapes.

## 16.8 Do different versions of the engine agree?

The four stages of Kairos's development have 4,000 games each, and they play with different evaluations. If the values were a property of the game, they should be similar in all four.

They are only partly similar. With one timeline, the second stage gives a Knight 3.2 Pawns, a Bishop 3.6 and a Rook 4.2, the third stage 1.8, 2.3 and 1.7, and the latest one has a Rook that is negative. In the earliest stage the Pawn itself is so uncertain that there are no values at all. The intervals are very wide (in the second stage the Rook could be anywhere from 1.6 to 55), but even so the second stage and the latest one contradict each other about the Rook, because in the latest one its whole interval is below zero ($-30$ to $-1$). A Rook can't have a negative value, so I read this as a sign that 4,000 games are too few and that something besides material differs between those games. With all 23,964 games of the strongest versions the Rook is back at 1.6. Still, this is a warning. The result with 47,681 games rests on putting very different engines together, and I can't show that each of them would give the same answer.

## 16.9 The pieces of other variants

One of the variants, Fairy - Global, uses all of the special pieces on one board, and Kairos played 2,344 usable games of it. Table 20 shows the values with one timeline. Those games come from only 14 distinct openings (17 before filtering, and 13 with one timeline), too few to cluster by opening, so here the standard errors are clustered by game instead and are narrower than opening-clustered intervals would be.

**Table 20.** Values in the variant with all special pieces, one timeline, 2,333 games (from 13 openings, with standard errors clustered by game rather than by opening).

| Piece | In Pawns | 95% interval |
|:--|:--:|:--:|
| Brawn | 1.2 | 0.8 to 2.1 |
| Knight | 1.8 | 1.1 to 3.6 |
| Bishop | 2.1 | 1.2 to 4.1 |
| Rook | 2.3 | 1.3 to 4.5 |
| Common King | 3.6 | 2.2 to 7.3 |
| Princess | 4.7 | 3.0 to 9.4 |
| Queen | 6.3 | 4.0 to 12.4 |
| Unicorn | unknown | −4.2 to 6.3 |
| Dragon | unknown | −4.6 to 3.5 |

The Common King, which moves like a King but can be lost, is worth more than a Bishop here, and the Princess is between the Rook and the Queen, as it should be. Those two fit the geometry well. The Unicorn and the Dragon can't be measured, and there is a simple reason, because with only one timeline the Unicorn has few moves and the Dragon has none at all. In this variant the Rook isn't below the Knight and the Bishop, but the three intervals overlap almost completely, and the starting position has two full rows of other pieces.

# 17. Games without a piece

## 17.1 Why this answers more than a regression

Everything in Section 16 has the same weakness. The players chose which pieces they lost. If somebody gives up a Queen because they already see the mate, the Queen looks worthless, and no model can repair that, because the reason for the sacrifice isn't in the data.

But I can remove the choice. If two copies of the same engine play each other and one of them starts without a Rook, then nobody sacrificed anything. The Rook is gone for no reason at all, and if this side now wins less often, the missing Rook is the cause. In the same way, a medical trial gives a drug to random people instead of asking who already takes it.

I did this first from the start of the game (Sections 17.2 to 17.7), with Kairos at several levels, with two changed versions of it, and with a second engine. Then I took pieces away in the middle of real games with one or more timelines (Sections 17.8 and 17.9). For every run I wrote down the main tests and the analysis before any game was played, and stored a fingerprint of that plan with the first games.

## 17.2 How the games were played

Kairos plays both sides. One piece is missing on both starting boards of Turn Zero (the boards of turn 0 and turn 1), because otherwise a copy of it would still stand in the past. I did this for both Rooks, both Knights, both Bishops, the Queen and four of the Pawns, each of them once for White and once for Black, which makes 22 cases. There is also a control where nothing is missing.

If every game started from the same position, I would see almost the same game many times. So each game begins with 4 random moves, 2 for each side. I only kept openings that Kairos itself scores as close to equal when all pieces are there, that don't touch the square of the missing piece, and that are legal without it. That left 1,000 different openings for every case, and each one is played twice. The engine also gets a slightly different number of positions to calculate on every move, up to 15% more or less, so that the two games rarely repeat each other. Some still do, 5% of the games at level A and under 1% at the other levels, and since all games from one opening form one cluster in the analysis, a repeat adds no false certainty.

I fixed the two main tests, the number of games and the analysis in a written plan before the first of these games was played. The main tests are whether the two Rooks cost less than the two Bishops, and whether they cost less than the two Knights. Everything else that I compare in this section is exploratory, which means that I looked at many things and some of them can be a coincidence.

The games were played at four levels.

- **A** has 1,000 calculated positions per move.
- **B** has 10,000, and this is the main level.
- **C** also has 10,000, but the neural network of Kairos is switched off and only its older, hand-written evaluation is left.
- **D** has 100,000.

Each level has 46,000 games. D was played in two parts, 11,500 games first and the other 34,500 a week later with the same engine, with a plan of its own. Almost all games end in checkmate. A few end in a stalemate in which all Kings of one side stand on inactive timelines, which Kairos scores as a loss for that side, as tournaments do ("exiled kings", 0.1% of the games at level B).

## 17.3 From a score to a cost

A side that starts without the h-Rook scores 30.4% as White and 32.4% as Black at level B. To compare pieces, I turn both scores into the logarithm of the odds, just like in Section 15, and take the average,

$$\frac{1}{2}\left(\ln\frac{0.304}{0.696} + \ln\frac{0.324}{0.676}\right) \approx \frac{-0.828 - 0.735}{2} \approx -0.782.$$

It's useful to average White and Black, because any advantage of moving first helps one of them and hurts the other, so it cancels. The result is negative since the side loses something, and I call the opposite number the *cost* of the piece. To make it easier to read, I put it on the Elo scale that chess players know, where 400 points mean odds of 10 to 1,

$$0.782 \cdot \frac{400}{\ln 10} \approx 136 \text{ Elo}.$$

So starting without the h-Rook is like playing against an opponent who is 136 Elo stronger. Before taking the logarithm, every cell's score uses a small continuity correction, adding half a point to the wins and one to the number of games, so that extreme cells near 0% or 100% stay finite. The margins of error are calculated with whole openings as the unit, because two games from the same opening aren't independent.

## 17.4 A Rook costs less than a Bishop and less than a Knight

**Table 21.** What it costs to start without a piece, in Elo. Every value is the average of both pieces of this kind (the Queen has only one). The last two rows are the main tests, with 95% intervals.

| | A (1,000) | **B (10,000)** | C (no network) | D (100,000) |
|:--|:--:|:--:|:--:|:--:|
| Rook | 48 | **95** | 119 | 137 |
| Knight | 92 | **160** | 157 | 200 |
| Bishop | 98 | **170** | 202 | 214 |
| Queen | 418 | **595** | 458 | 803 |
| Rook minus Bishop | −50 (−61 to −38) | **−74 (−86 to −62)** | −83 (−96 to −70) | −77 (−89 to −64) |
| Rook minus Knight | −45 (−56 to −33) | **−65 (−77 to −53)** | −37 (−50 to −25) | −63 (−75 to −50) |

Both main tests come out clearly. At level B the Rook costs 74 Elo less than the Bishop and 65 Elo less than the Knight, and chance can't explain differences of 12 and 11 standard errors. The other three levels show the same order. This also settles the part that was still open in Section 16.2, where the Rook was only *probably* below the Knight. For Kairos, and for pieces that are missing from the start, it is.

The unit needs a change here. In Section 16 I divided everything by the Pawn, as it's the tradition, but the next table will show that there is no such thing as "the Pawn". So I use the Bishop from now on.

**Table 22.** The same costs compared with a Bishop, with 95% intervals, next to the regression of Section 16.2.

| | A | **B** | C | D | Regression, one timeline |
|:--|:--:|:--:|:--:|:--:|:--:|
| Rook | 0.49 (0.40 to 0.59) | **0.56 (0.51 to 0.62)** | 0.59 (0.54 to 0.64) | 0.64 (0.60 to 0.69) | 0.51 (0.30 to 0.72) |
| Knight | 0.95 (0.84 to 1.07) | **0.94 (0.88 to 1.02)** | 0.77 (0.72 to 0.83) | 0.93 (0.88 to 1.00) | 0.80 (0.67 to 0.94) |
| Queen | 4.29 (3.88 to 4.77) | **3.51 (3.26 to 3.79)** | 2.27 (2.12 to 2.43) | 3.75 (3.44 to 4.08) | 2.84 (2.25 to 3.55) |

For the Rook the two methods agree, 0.56 and 0.51 of a Bishop. I find this convincing, since they have so little in common. One looks at positions from finished games that the engine reached by its own choices, and the other takes a piece away by force and waits for the result. The regression was therefore right about the Rook on one timeline, in spite of its problem with sacrifices.

The closest numbers for normal chess go the other way. From games in which the engine Leela gave material odds to strong players, Kaufman (2025) puts the odds of a Knight at about 3 times those of the f-Pawn, a Bishop at 3.5, a Rook at 4 and a Queen at 8. A Rook given as odds is then worth about 1.14 Bishops, twice as much as in these games, even though Leela's rook odds also take the cheaper Rook from a1. Those games had other engines, opponents and openings, though, so I played the same experiment in normal chess myself (Section 17.11).

The Knight comes out higher than in the regression. With the network it's practically equal to a Bishop, and only the hand-written evaluation gives it 0.77. And the Queen goes from 2.3 to 4.3 Bishops, so for her I wouldn't trust anything more precise than "more than two". At level D the side without her wins only 20 of 1,972 games as White and 17 of 1,954 as Black, about 1% each, so her 3.75 there rests on very few games.

The slow levels also answer a question about speed. The author of Kairos writes that fast games undervalue material, and in Elo this is true, because every kind of piece costs more when the engine thinks longer. The same was seen in normal chess, where new piece values for Stockfish were worse in fast games and better in slow ones (Stockfish Developers, 2018). A missing piece also costs more in normal chess when the engine searches more. For Stockfish a missing Knight cost 538 Elo at 10,000 positions per move and 984 at 160,000 (Laskos, 2016). But the Rook doesn't catch up with the Bishop in Elo. Measured in Bishops it does get closer, from 0.49 to 0.56 and 0.64. The step from level B to level D was the main test of the second part of level D, and it's 0.08 (0.01 to 0.15, $p = 0.03$). The second engine shows the same rise from one level to the next (Section 17.7). The games of a Rook against a Bishop below go the other way, though. At the stronger level they show the gap growing, even when it is measured in Bishops. So the values change with the strength of play, and for the Rook the direction depends on how I measure. A ratio between two pieces is then a value at a given strength of play and not a constant of the game. I haven't found a study of normal chess that checked this with one engine at several strengths, so it may be true there as well.

A ratio of two missing pieces still compares two large losses, each measured on its own. So I also let Kairos play games in which one side has a Bishop or a Knight where its Rook should be, or a Rook in place of its Bishop or Knight, while the other side is normal (run S, 34,000 games at 10,000 positions per move, with the openings of level B). Both sides then have the same number of pieces, and the scores stay close to 50%. The plan with its two main tests was written before the games.

**Table 23.** A Rook against a Bishop or a Knight in one game, for Kairos at 10,000 positions per move (run S) and at 100,000 (run S2), and for ftxi at one second per move (run SF). The gain says how much better the side with the exchanged piece scores, in Elo, as the mean of White and Black, with 95% intervals. The last two rows are the main tests, with $p$-values corrected for testing two things in each run (Holm).

| Start of one side | Kairos, S | Kairos, S2 | ftxi, SF |
|:--|:--:|:--:|:--:|
| Bishop on a1 instead of the Rook | +91 (80 to 103) | +163 (150 to 176) | +37 (27 to 48) |
| Bishop on h1 instead of the Rook | −34 (−45 to −22) | −42 (−53 to −31) | +3 (−7 to 14) |
| Rook on c1 instead of the Bishop | −119 (−131 to −107) | −159 (−171 to −147) | −27 (−38 to −17) |
| Rook on f1 instead of the Bishop | −63 (−74 to −51) | −82 (−94 to −71) | −4 (−15 to 6) |
| Knight on a1 instead of the Rook | −10 (−21 to 1) | −15 (−25 to −5) | −10 (−21 to 1) |
| Knight on h1 instead of the Rook | +37 (26 to 48) | +45 (34 to 56) | −10 (−21 to 1) |
| Rook on b1 instead of the Knight | −60 (−72 to −49) | −62 (−72 to −51) | 0 (−11 to 11) |
| Rook on g1 instead of the Knight | −108 (−120 to −96) | −156 (−169 to −143) | +3 (−8 to 13) |
| Rook minus Bishop, all four together | −60 (−66 to −54), $p < 10^{-80}$ | −91 (−97 to −85), $p < 10^{-180}$ | −18 (−23 to −13), $p < 10^{-9}$ |
| Rook minus Knight, all four together | −49 (−55 to −43), $p < 10^{-60}$ | −62 (−68 to −56), $p < 10^{-90}$ | +6 (1 to 11), $p = 0.03$ |

Both main tests pass clearly. In a game with the same number of pieces on both sides, the Rook is worth 60 Elo less than a Bishop and 49 Elo less than a Knight, and White and Black agree within 7 Elo. That is about four fifths of what the missing pieces of level B predict (74 and 65 Elo), so the costs nearly add up, and the order of the pieces doesn't depend on measuring a piece by its absence.

The square matters a lot, though. A Rook on the square of a minor piece loses 91 Elo against the Bishop and 84 against the Knight, while a minor piece in a corner gains only 29 and 14. A Rook on c1 or g1 is shut in behind its own pieces, and a Bishop in a corner needs a Pawn move before it can do anything, so neither direction is a clean comparison, and the main tests use the mean of both. The only start where the Rook clearly does better is the Bishop on h1. That side can't castle short any more, since the new piece has no right to castle, and the h-Rook was already the most expensive Rook in Table 24.

I then played the same 34,000 games twice more, each with its own plan written before the games. In run S2 Kairos searched 100,000 positions per move, as at level D, and in run SF ftxi played at one second per move, as at level F3. I expected the gap to shrink at the stronger level, since the ratio of missing pieces had risen, but it grew. The Rook is now worth 91 Elo less than the Bishop and 62 less than the Knight, which is 31 and 13 Elo more than in run S. Both differences pass the planned comparison, with $p < 10^{-13}$ and $p = 0.002$ after the correction, in one fit where an opening counts as one cluster in both runs. Every cost grows in Elo when the engine searches more, so I also divided each gap by the cost of a missing Bishop at the same strength, 170 Elo at level B and 214 at level D. Then the gap to the Knight stays at 0.29 of a Bishop, but the gap to the Bishop grows from 0.35 to 0.42 of a Bishop. This last step is exploratory, and its intervals just touch (0.31 to 0.39 and 0.39 to 0.46). So in one game the Rook doesn't get closer to the minor pieces with stronger play by either measure, while its ratio of missing pieces rose from 0.56 to 0.64. With only the first quarter of level D I could still blame chance for this. With all of it I can't, so the two kinds of games seem to measure different things (Section 21.2).

ftxi again gives smaller gaps. The Rook is worth 18 Elo less than the Bishop, so that order holds for ftxi in a balanced game as well. But it's worth 6 Elo *more* than the Knight ($p = 0.03$), the only main test in this paper in which the Rook comes out clearly above a minor piece. This confirms what the missing pieces of ftxi suggested, that the order of the Rook and the Knight depends on the engine. For ftxi the square matters much less, too. A Rook shut in on c1 or g1 loses 27 Elo or nothing at all, against 108 to 159 Elo for Kairos, so the large losses of a shut-in Rook belong mostly to Kairos.

## 17.5 The two Rooks aren't the same piece

![**Figure 12.** The cost of every single piece (except the Queen, at 595 and 803 Elo) at 10,000 positions per move (blue) and at 100,000 (orange). The lines are 95% intervals. Left of zero, a side plays better *without* the piece.](figures/fig_missing_piece.png)

**Table 24.** The cost of every single piece, in Elo. The letters are the files where the pieces start.

| Missing piece | A | **B** | C | D |
|:--|:--:|:--:|:--:|:--:|
| Rook a | 40 | **54 (43 to 65)** | 110 | 61 (50 to 72) |
| Rook h | 56 | **136 (124 to 148)** | 128 | 214 (201 to 227) |
| Knight b | 70 | **120 (108 to 132)** | 122 | 125 (113 to 137) |
| Knight g | 115 | **200 (187 to 212)** | 192 | 275 (260 to 290) |
| Bishop c | 89 | **155 (142 to 167)** | 203 | 166 (154 to 179) |
| Bishop f | 106 | **185 (172 to 197)** | 201 | 262 (248 to 276) |
| Pawn a | −22 | **−34 (−45 to −23)** | −33 | −70 (−80 to −59) |
| Pawn d | −54 | **−120 (−133 to −107)** | −92 | −183 (−197 to −169) |
| Pawn f | 39 | **84 (73 to 96)** | 34 | 101 (89 to 112) |
| Pawn h | −7 | **−6 (−16 to 5)** | −22 | −12 (−23 to −2) |

The average hides a big difference. The a-Rook costs only 54 Elo, and the h-Rook costs 136, which is more than twice as much. At the slowest level it's 61 against 214. The h-Rook then costs even more than the Knight and the Bishop from the other side of the board. So "a Rook is worth half a Bishop" is true for the average, but it describes neither of the two Rooks well.

The Knights and the Bishops show the same pattern. The pieces that start on the King's side (f, g and h) cost more than those that start on the Queen's side, and the gap grows when the engine thinks longer. If I only compare pieces from the same side, the Rook is the cheapest of the three on both sides and at all four levels.

Why are the King's pieces more expensive? They could be guarding their own King, or they could be closer to the other King, which stands on the same side. Exchanging the King and the Queen of both players would only give a mirror image of the same game, so it can't separate the two. I used three other starts instead (run K), each with 1,000 new openings and at 10,000 positions per move. In the first, only White's King and Queen change places (the game's own variant "Half Reflected"), so White's pieces near its own King are now far from the enemy King. In the second, both sides start without a Queen, and in the third, nobody may castle.

**Table 25.** Run K, the three main tests, in Elo, with 95% intervals and $p$-values corrected for testing three things (Holm). The last two columns show the same difference for the side without the piece playing White and playing Black. They are exploratory.

| Start | What is compared | Difference | $p$ | As White | As Black |
|:--|:--|:--:|:--:|:--:|:--:|
| White's King and Queen exchanged | pieces near their own King minus pieces near the enemy King | +14 (4 to 24) | 0.017 | +17 (2 to 32) | +11 (−2 to 24) |
| No Queens | f-, g- and h-pieces minus a-, b- and c-pieces | −1 (−13 to 11) | 0.88 | −3 (−18 to 13) | +1 (−16 to 18) |
| No castling | h-Rook minus a-Rook | +23 (7 to 39) | 0.017 | +20 (−3 to 43) | +26 (3 to 50) |

Without Queens the gap between the two sides disappears completely, for all three kinds together, and the two colours on their own show the same in all three tests. Guarding one's own King matters a little, 14 Elo, which is small compared with the 82 Elo between the two Rooks at level B. That 14 is an average over kinds that disagree, though. In this start White scores only 40.5% with nothing missing, so Kairos plays it worse than the normal one, and for Black the Rook near the enemy King costs 49 Elo more than the one near its own, while the Bishop near its own King costs 51 more. And without castling the h-Rook still costs 23 Elo more than the a-Rook, so castling explains part of the Rook's gap but not all of it. The gap needs the Queens on the board. I can't say yet what the Queen does there, and the size of the gap also belongs mostly to Kairos, as Section 17.7 shows.

## 17.6 A side without its d-Pawn plays better

The Pawns are the strangest part of the table. The f-Pawn costs about as much as half a Bishop, the h-Pawn costs nothing, and a side that starts without its a-Pawn or its d-Pawn even does *better*. With equal or normal-chess values (Section 17.7) the f-Pawn costs more than either Rook and the h-Pawn also turns negative, so these costs measure the opening of lines and the cover of the King more than material. A missing a-Pawn or h-Pawn opens a file for the Rook behind it, which would fit a Rook that is cheap because it is shut in, although I haven't tested this. Without the d-Pawn, White scores 71% and Black 62%.

This doesn't mean that a Pawn is bad. The missing d-Pawn opens two lines at once, the file of the Queen and the diagonal of the Bishop on c1, and since the Pawn is missing on every starting board, both lines are open on the oldest boards too. If White has no d-Pawn, its Queen moves within White's first 4 moves in 74% of the games, compared with 43% normally, White is the first one to travel to another board in 66% of them instead of 50%, and the games are shorter, 30 actions instead of 47. Much of the gain comes from an early attack through time on f7, which I describe at the end of this section.

The other engines change the picture (Section 17.7). ftxi plays the same openings and loses 77 Elo without its d-Pawn at one second per move, and 66 Elo with the faster copy, which is the normal sign. In Kairos the effect is there at every level, but it's smaller when the engine knows less about pieces, $-120$ Elo at level B, $-92$ without the network and $-55$ with its own piece values replaced, although taking away only its mobility terms makes it larger (below). So the openings can't be the reason on their own, since ftxi plays the same ones, and the network isn't the whole reason either. I don't know of any case in normal chess where a side does better without a Pawn or a piece, apart from variants like Antichess, where losing material is the aim (Pav, 2025). The games and eight more runs show that it comes from the starting position, as played by an engine that searches deep enough.

It isn't an effect of the colours either. Table 26 shows the scores of both colours separately.

**Table 26.** The score of a side that starts without its d-Pawn or its f-Pawn, playing White and playing Black. The first column is White's score when nothing is missing, so Black's is the rest to 100%. Kairos at levels B, C and D, in runs E and X, and ftxi at F2 and F3.

| Engine | White, nothing missing | No d-Pawn, as White | No d-Pawn, as Black | No f-Pawn, as White | No f-Pawn, as Black |
|:--|:--:|:--:|:--:|:--:|:--:|
| Kairos, B | 47.6% | 70.6% | 62.4% | 37.4% | 38.7% |
| Kairos, C (no network) | 49.6% | 67.9% | 57.7% | 43.2% | 47.0% |
| Kairos, D (100,000) | 48.3% | 79.2% | 68.3% | 36.5% | 35.3% |
| Kairos, E (equal values) | 50.5% | 61.2% | 54.4% | 32.2% | 29.4% |
| Kairos, X (values of normal chess) | 50.2% | 61.2% | 54.3% | 33.8% | 32.8% |
| ftxi, F2 | 49.0% | 36.1% | 42.1% | 43.8% | 42.6% |
| ftxi, F3 | 49.9% | 38.5% | 42.7% | 45.0% | 46.4% |

In every Kairos run a side without its d-Pawn scores more than it would with all its pieces, with both colours, and for ftxi it scores less with both. White gains more than Black, for example 71% against 48% at level B, while Black has 62% against 52%. So moving first helps a side that has the d-file open, but it doesn't decide the sign. The f-Pawn costs something with both colours in both engines.

A last check tested whether this is a blind spot that Kairos shares with itself (run P, 10,000 games, with a plan written before them). If both sides miss the same answer to the early Queen, a side with all its Pawns that searches ten times as many positions, 100,000 instead of 10,000, should find it. It doesn't. In the control games the weaker engine scores only 6% with both colours. Without its d-Pawn the same weaker engine scores 45% as White and 22% as Black, while without its f-Pawn it stays at 7%. So the side without the d-Pawn gains even more against an opponent that searches ten times as much, and a blind spot that two equal searches share can't explain it. In log-odds this is 335 Elo better than the control (300 to 370), but I wouldn't trust the size, since near 6% the log-odds stretch every difference. The second main test, how much the cost changes when the stronger engine is on the other side, moved by the same amount for the f-Pawn (−253 and −262 Elo), so that part comes from the gap in strength and not from the d-file. So more search on the defending side doesn't find an answer, and the attack below explains why.

**The attack.** I replayed the games move by move to see which piece makes each move (Appendix C, item 10). The most common start of White without its d-Pawn at level B is the Bishop from c1 to f4, then a jump of the Bishop three turns back in time to take the Pawn on f7 of turn 1, and then the Queen from d1 to d5 (276 games, all won by White). The second most common is the same with the Queen, which goes to d5 and from there takes on f7 of turn 2 (177 games, 99% won). On those old boards the Pawn on f7 is guarded only by the King, and the opponent can't add a defender any more, because the boards are in the past. After the King takes back, the Queen gives check from d5 on the new timeline, which works only because d2 is empty there too. White gives away material to do this, 2.5 Pawns net in the first ten actions, and still scores 71%.

Table 27 shows how often a side without its d-Pawn takes on f7 (f2 for Black) by travelling to another board in its first three moves. In games of Kairos against itself, over the eight levels and runs, it happens in 30% to 45% of White's games and in 11% to 21% of Black's, against 1% to 5% with nothing missing (11% and 21% at 50 positions per move, where weak play gives the chance more often), and the side wins 86% to 100% of these games. This also explains run P, where the weaker side wins 93% of its White games with the attack, although the defender searches ten times as much.

**Table 27.** How often the side without its d-Pawn takes on f7 (f2 for Black) by travelling to another board within its first three moves, and its score with and without this attack. The last column is the score of the same colour with nothing missing. Kairos at levels B and D, the weaker side in run P, Kairos at 50 positions per move against itself (DK) and against ftxi (DX), and ftxi at F3.

| Games | Colour | Attack | Score with it | Score without it | Nothing missing |
|:--|:--:|:--:|:--:|:--:|:--:|
| Kairos, B | White | 38% | 98% | 54% | 48% |
| Kairos, B | Black | 17% | 94% | 56% | 52% |
| Kairos, D | White | 40% | 99% | 66% | 48% |
| Kairos, D | Black | 13% | 98% | 64% | 52% |
| Run P, weaker side | White | 33% | 93% | 21% | 7% |
| Run P, weaker side | Black | 8% | 75% | 17% | 6% |
| Kairos, 50 positions (DK) | White | 30% | 89% | 40% | 47% |
| Kairos against ftxi (DX) | White | 23% | 89% | 57% | 74% |
| ftxi, F3 | White | 0% | | 39% | 50% |

Table 27 also shows that even when the capture doesn't happen in the first three moves, the side without its d-Pawn still scores 66% and 64% at level D (54% and 56% at level B), and at level DD it scores 69% with either colour. That is well above the 47% to 53% that the same colour scores with nothing missing. Some of these games still see a time-travel capture on f7 or f2 later on. Counting such a capture at any turn raises the share from 40% to 57% for White and from 13% to 35% for Black at level D (winning 96% and 92% of them), and to 60% and 40% at level DD (winning 97% and 96%). The same capture also happens in about a fifth of the games with nothing missing, though, so not every late one is the attack I described above. In the remaining games that never make that capture, the side without its d-Pawn still scores 57% and 56% at level D (60% and 58% at DD), so the threat of the attack and the open Queen and Bishop lines add a substantial advantage on their own.

I searched six positions of level D just before the capture, with 20 million positions each. In three of them Kairos finds a forced mate, in 5, in 5 and in 1. In one more it scores White as clearly winning, in one as a little better, and one search didn't finish in the time I gave it. A forced mate found by the search doesn't depend on the evaluation, and an exact search of every defence, without any pruning, confirms the last two moves of the first one. In both mates in 5 the line is the capture, the King takes back, and the Queen gives check from d5. So in these positions the missing d-Pawn gives a win by force.

ftxi never plays this attack, in none of its 12,000 games without the d-Pawn, and since the open lines also expose its own King, it loses more than it gains. I tested the rest with a plan written before five new runs of 10,000 games each and three of 2,500 with ten and a hundred times the search (Appendix B). Without Kairos's mobility terms, which value open lines the most and count the missing Pawn as a gain of about three Pawns in the first position, the d-Pawn still costs $-122$ Elo ($-135$ to $-108$), and $-175$ ($-204$ to $-147$) when that version searches ten times as much. With the mobility terms and the same larger search it costs $-165$ ($-194$ to $-136$), only 11 Elo less ($-39$ to $+18$), so the result doesn't come from what Kairos believes about open lines. One test of the plan, which compared games where only the side without the Pawn had the mobility terms with games where only its opponent had them, pointed by the plan's rule to the side with the Pawn. I set that reading aside after the games, because the attack was played and won equally often either way, and I explain why in Appendix B. Against ftxi, Kairos at only 50 positions per move still plays the attack in 23% of its White games and wins 89% of them. But in its other games ftxi attacks the King on e1 along the diagonal from a5, which the d-Pawn normally closes, and Kairos then loses a missing d-Pawn like a missing f-Pawn, $+109$ and $+101$ Elo. ftxi without its d-Pawn against Kairos has the normal sign as well ($+79$).

So a missing d-Pawn opens lines for both sides. Whether it helps depends on whether the player finds the attack on f7, which needs a search that sees a combination through time, and on whether the opponent can punish the open King. Kairos finds the attack more often as it searches more, and the d-Pawn's cost goes from $-54$ Elo at 1,000 positions per move to $-120$ at 10,000, $-183$ at 100,000 and $-219$ ($-253$ to $-185$) at 1,000,000, where the side without it plays the attack in 43% of its White games and wins every one of them. At that level an engine timed out in 416 of the 2,500 games, fewer of them in the games without the d-Pawn, since the attack ends games early. Counting every one of them as a loss for the side without the d-Pawn still leaves $-145$ Elo. I can't show that perfect play agrees, since there is no stronger engine to check it, but the result belongs to the starting position and not to Kairos's evaluation.

What it does prove is that the Pawn can't be the unit. Depending on the file, its cost goes from $-120$ to $+84$ Elo, and a value that is divided by it can come out as almost anything.

## 17.7 Is this only what Kairos believes?

Nobody chose to lose a piece here, but it's still Kairos who plays without it. If the engine thought that a Rook is useless, it would play as if this was true, and the games could simply show that. Level C already removes the network, and the Rook still costs the least there. There is also a smaller argument, which is that the engine doesn't know the result itself. On its first move at level B, Kairos scores the position without the h-Rook as clearly worse than the position without the g-Knight ($-104$ against $-51$ on its own scale), while in the games it's the other way around, 136 Elo against 200. But the evaluation still guides every move, so I tested the question in two stronger ways.

The first is to change what Kairos knows. In run E I removed both networks, the tables of normal chess and every term about a single kind of piece, and gave the Rook, the Knight and the Bishop the same value everywhere. In run X the pieces have the values of normal chess instead, 1, 3, 3, 5 and 9, so this engine believes that a Rook is worth more than a Bishop and plays *against* my result. The search and the rules are still those of Kairos, and the games are the same 46,000 as at level B.

The second is a different engine. ftxi doesn't use any piece values in the mode I used, since it plays random games to the end and counts who wins. It played the same 46,000 games at 0.1 seconds per move (F1), at one second (F2, the main level fixed in advance), and at one second with a copy of the program that I made about 1.6 times faster (F3). Before the games of F3, the same job let both programs search 101 positions with fixed random numbers and checked that every move and every score was identical.

**Table 28.** The same experiment with other engines, in Bishops and in Elo, with 95% intervals. Levels B and C are Kairos from Table 22. The costs in Elo can't be compared between Kairos and ftxi, because ftxi is much weaker and weak play pulls every result towards 50%.

| | Kairos, B | Kairos, C (no network) | E (equal values) | X (values of normal chess) | ftxi, F2 | ftxi, F3 |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|
| Rook, in Bishops | 0.56 (0.51 to 0.62) | 0.59 (0.54 to 0.64) | 0.77 (0.70 to 0.84) | 0.74 (0.68 to 0.81) | 0.65 (0.49 to 0.84) | 0.74 (0.58 to 0.92) |
| Knight, in Bishops | 0.94 (0.88 to 1.02) | 0.77 (0.72 to 0.83) | 0.95 (0.88 to 1.03) | 0.94 (0.87 to 1.02) | 0.50 (0.35 to 0.67) | 0.79 (0.63 to 0.98) |
| Queen, in Bishops | 3.51 | 2.27 | 2.96 | 2.84 | 3.05 | 2.97 |
| Rook minus Bishop, Elo | −74 (−86 to −62) | −83 (−96 to −70) | −34 (−45 to −22) | −40 (−51 to −28) | −18 (−28 to −7) | −15 (−25 to −4) |
| Rook minus Knight, Elo | −65 (−77 to −53) | −37 (−50 to −25) | −26 (−38 to −15) | −31 (−42 to −19) | +8 (−3 to 18) | −3 (−14 to 8) |
| h-Rook minus a-Rook, Elo | 82 | 18 | 31 | 10 | 15 | 14 |
| g-Knight minus b-Knight, Elo | 79 | 70 | 26 | 24 | 16 | 16 |
| d-Pawn, Elo | −120 | −92 | −55 | −54 | +77 | +66 |

With equal values and with the values of normal chess, the Rook is still the cheapest piece, at 0.77 and 0.74 of a Bishop, and both main tests pass in both runs. X is the strongest case, because that engine thinks a Rook is worth $\frac{5}{3}$ of a Bishop and still plays worse without a Bishop than without a Rook. The gaps are about half as large as with Kairos's own knowledge, so part of the 0.56 at level B is the engine's opinion, but not all of it.

ftxi agrees on one of the two tests. At the main level F2 the Rook costs 0.65 of a Bishop, and the difference passes the test fixed in advance ($p = 0.0015$ after the correction), and with the faster copy it's 0.74 ($p = 0.015$). But the Knight is as cheap as the Rook for ftxi, and the second test fails at both levels. At 0.1 seconds (F1) ftxi is too weak for any of these pieces to matter, as they all cost between $-13$ and 1 Elo.

So the Rook is below the Bishop for two engines that work in completely different ways, and for Kairos even when it is told the opposite. That the Rook is also below the Knight holds for Kairos in every version, but not for ftxi, which in a balanced game even puts the Rook 6 Elo above the Knight (run SF, Section 17.4). So it depends on the engine, and I can't claim it for the game itself. For both engines the Rook's share of a missing Bishop rises with the strength of play. But in a balanced game Kairos's gap to the Bishop grows with strength instead (Section 17.4), so this rise isn't certain.

The last three rows show what depends on the engine. The pieces on the King's side cost more in every engine, but the h-Rook's extra 82 Elo at level B shrinks to between 10 and 31 Elo everywhere else, and the g-Knight's extra 79 Elo stays at 70 without the network but falls to about 25 when the piece terms are gone as well, and to 16 in ftxi. And the d-Pawn has the normal sign only in ftxi, which never plays the attack of Section 17.6.

## 17.8 In the middle of the game

A piece that is missing from the first move shows what it's worth over the whole game, which isn't the moment when pieces are usually lost, and it says nothing about several timelines. So in runs M and M2 I took pieces away in the middle of real games.

The positions come from 48,133 of the 48,992 standard Kairos games of Section 13.3. The other 859 were left out for how they were recorded. 694 begin with a prepared opening of 35 or more actions, and those actions have no scores, 21 have no scores at all, and 144 were skipped only because their file writes the same starting position slightly differently. From the rest I took one position per game, chosen at random among those after action 8 where the player to move isn't in check, Kairos's own score is within 50 of even, and one board that this player must move on has a Rook, a Knight and a Bishop of theirs. I took 2,000 positions each with one, two, and three or more active timelines. From that board I took away one piece of the player to move, a Rook, a Knight, a Bishop, and the Queen or a Pawn if there was one. In the main version the piece also disappears from the earlier boards of the same timeline, followed back move by move, as if it had never been there. In the second version it's taken only from the last board, as in a capture. Other timelines keep their copies. Kairos played every case twice at 10,000 positions per move (M, 101,606 games), and the first 400 positions of each group also at 100,000 (M2, 20,358 games). The main tests, fixed in advance, were the Rook against the Bishop and against the Knight with two or more timelines, in the main version.

**Table 29.** What it costs to lose a piece in the middle of the game, from its board and its earlier boards, in Elo with 95% intervals. M2 has too few positions with three or more timelines to show them separately.

| | 1 timeline | 2 timelines | 3 or more | 1 timeline, M2 | 2 or more, M2 |
|:--|:--:|:--:|:--:|:--:|:--:|
| Rook | 147 (130 to 163) | 34 (20 to 49) | 29 (16 to 41) | 179 (144 to 215) | 32 (12 to 51) |
| Knight | 222 (205 to 239) | 74 (59 to 90) | 65 (51 to 79) | 305 (263 to 347) | 97 (75 to 119) |
| Bishop | 237 (220 to 254) | 85 (70 to 101) | 53 (39 to 67) | 279 (239 to 319) | 73 (53 to 94) |
| Queen | 669 | 274 | 199 | 784 | 275 |
| Pawn | 54 | 4 | 16 | 38 | 10 |
| Rook, in Bishops | 0.62 (0.55 to 0.68) | 0.40 (0.25 to 0.55) | 0.54 (0.33 to 0.76) | 0.64 (0.53 to 0.77) | 0.43 (0.18 to 0.69) |
| Knight, in Bishops | 0.94 (0.86 to 1.02) | 0.87 (0.70 to 1.08) | 1.23 (0.97 to 1.61) | 1.09 (0.94 to 1.28) | 1.33 (1.01 to 1.81) |

The Rook is the cheapest piece in every group and at both strengths. Both main tests pass by a wide margin. With two or more timelines the Rook costs 38 Elo less than the Bishop (27 to 48) and 39 less than the Knight (28 to 49), and 42 and 66 Elo less at M2. With one timeline the Rook's value in Bishops is close to what the start of the game and the regression gave, so three different methods now agree on it. Unlike at the start, it hardly changes with strength here. With two or more timelines together it's 0.45 in run M and 0.43 in M2. At M2 with two or more timelines, the Knight also edges ahead of the Bishop by 24 Elo (1 to 48, $p = 0.043$, or 1.33 Bishops, exploratory).

Why is the Rook so cheap? Before taking each piece away, I counted what it could do. With one timeline the Rook had 1.8 moves on its own board on average, the Bishop 3.6 and the Knight 4.6, and the Rook had almost no moves to other boards, 0.14 against 2.5 and 4.6 (and 0.19 to 0.31 against 4.2 to 7.2 on two and more timelines). If I explain the points lost per game by the kind of piece together with these counts, pooled across all timeline groups in run M, the gap between the Rook and the Bishop shrinks by about a third, from 0.068 to 0.048 points per game, but it stays clearly below zero. Only one of the two counts does this work in run M. Each move on the piece's own board adds 0.015 points (standard error 0.0016), while moves to other boards add nothing once the kind of piece is known (0.0004, standard error 0.0014), and fitting each timeline group on its own gives the same pattern (moves to other boards $+0.0034$, standard error 0.0035, on one timeline and $+0.0005$, standard error 0.0016, on two or more, while moves on the piece's own board stay at $+0.0175$ and $+0.0132$). Two things qualify that zero, though. First, 97% of Rooks on one timeline and 83% to 89% on two or more have zero moves to other boards in these positions, so once the piece kind is in the model, the slope on moves to other boards mostly measures extra cross-board moves among Knights and Bishops rather than the jump from a blocked Rook to a mobile minor piece. Second, at ten times the search (run M2), moves to other boards do carry a positive slope on two or more timelines, $+0.0084$ (standard error 0.0036) next to $+0.0096$ (0.0039) for moves on the own board. Over all groups of M2 together the slope is $+0.0064$ (0.0032), and it falls to $+0.0034$ (0.0036) once captures, checks and forks are added, with checks at $+0.0385$ (0.0120). So in the middle game a Rook is cheap partly because it is shut in on its own board, perhaps partly because with stronger search moves to other boards start to count once timelines branch, and partly for reasons that immediate move counts don't capture. This analysis is exploratory, and M2 has only 400 positions in each group.

Taking the earlier copies as well costs more than taking only the piece on the last board, by 16 to 48 Elo with one timeline, but with more timelines there is no clear difference, except about 12 Elo for the Rook. My reading is that with one timeline the earlier boards are where a new timeline would start, so a piece's copies there are a reserve for travelling. I didn't test this.

## 17.9 With more timelines, a piece is worth less

Table 29 also answers the question that Section 16.1 left open. If material adds up over the boards, taking one piece from one of $n$ boards should cost the same whatever $n$ is. If its weight is one over the number of boards, as in an average per board, it should cost about one $n$-th of its value with one board. The mean cost of a Rook, a Knight and a Bishop falls from 202 Elo with one timeline to 65 with two, 60 with three, 41 with four, and 21 with five or more, which are 6.5 timelines on average (Figure 13). That is far from a sum. It's even a little below an average, which predicts 101, 67, 51 and 33 (using the mean of one over the number of timelines in the last group, $202 \cdot 0.1643 = 33.2$, slightly above the 31 on the smooth $\text{cost}/n$ curve at $n = 6.5$).

![**Figure 13.** The mean cost of losing a Rook, a Knight or a Bishop in the middle of the game, by the number of active timelines, with 95% intervals. The dashed line is what a sum predicts and the dotted line what an average per board predicts, both starting from the value with one timeline at 10,000 positions per move.](figures/fig_dilution.png)

These costs have a weakness, though. They come from the average score over many positions, and positions with more timelines are more decided before anything is taken away. In run Y (Section 19.3) every position was played twice with nothing missing, and the two games ended the same way in 59% of the positions with one timeline, 73% with two and 82% with three or more, where two coin flips would agree in 50%. If most results are already settled, losing a piece changes fewer of them, so the average moves less and the cost falls, even if the piece matters just as much in every single position.

To see how much of the fall this explains, I fitted run Y again with a model in which every position has its own starting advantage (Appendix B). The cost with two timelines is then 0.69 of the cost with one, and with three or more it is 0.53, where the average scores gave 0.51 and 0.28. Depending on how the model treats games that the engine repeated and pieces that matter more in some positions than in others, the shares go from 0.64 to 0.84 and from 0.48 to 0.68. A piece that cost the same within every position would show shares of about 0.75 and 0.53 on the scale of the average scores. The real ones are lower, so a piece does lose weight in every version. But the close match with one $n$-th belongs to one scale, and I can't claim it for the game. This check is exploratory, and it assumes that the starting advantages follow a normal distribution.

There is also a limit in the question itself. An average over $n$ boards is a sum multiplied by $1/n$, so taking away one piece can only show how fast its weight falls, and not whether players or engines should add or average.

Positions with more timelines also come later in their games, with a median of 39, 20 and 14 actions left until the end in the three groups, so pieces could simply matter less near the end. With the same number of actions left, 15 to 25, the cost is still 181 Elo with one timeline, 73 with two and 65 with three or more, and with one timeline it stays between 181 and 217 Elo however late the position is. So the stage of the game doesn't explain the fall, but this check doesn't control for how decided the positions are either. It is exploratory as well.

The order of the pieces doesn't have this problem, because the pieces are compared within the same group of positions. In run Y the Rook's value in Bishops moves by at most 0.03 between the versions of the model, for every number of timelines (the values are in Section 19.3).

The pieces don't lose weight at the same speed. Compared with the Bishop, the Knight gains with more timelines. At M it is 0.94 of a Bishop with one timeline, 0.87 with two and 1.23 with three or more, and at M2 1.09, 1.26 and 1.48. Its moves to other boards also grow the most, from 4.6 with one timeline to 7.2 with three or more. The Rook doesn't gain. And the Pawn falls too, from 54 Elo to 4 and 16, so it isn't only the pieces that move across boards that lose weight.

There are two limits. The positions come from Kairos's own games, so they are positions that this engine reaches. And the piece is always taken from a board that its owner must move on. A piece on a board that doesn't have to move could behave differently, and Section 19.4 shows that it does.

## 17.10 Do the engine's timeline weight and its sum of material matter in play?

Section 3.3 showed that Kairos gives a timeline a weight of 1.3 to 1.9 Queens, and Section 17.9 that a piece on one of several boards costs less. Neither says what these terms do when the engine plays. So I gave Kairos two switches and let each changed version play the normal Kairos, 4,000 games per run at 10,000 positions per move, from 2,000 openings close to even. Each switch was played with the evaluation that Kairos really uses, 75% network, and with the hand-written evaluation alone, where these terms live. The plan with its tests was written before the games (Appendix B).

Without its timeline weight Kairos plays worse in both cases. With the network it loses 17 Elo (−27 to −7, $p < 0.001$ after the correction), and with the hand-written evaluation alone it loses 383 Elo (−402 to −366) and scores only 10%. So the weight does real work for the engine. With the network the loss is small, which suggests that the network has learned most of what the weight says. This still isn't the value of a timeline for players. It only shows that an engine which ignores timelines plays much worse, unless something else, here the network, takes their place.

Averaging the material on the active boards doesn't help Kairos. With the network the two versions are even, +5 Elo (−6 to 15), and with the hand-written evaluation alone the version with averaged material loses 88 Elo (−99 to −77). The author of Fractal expects an engine that adds material up to create timelines too often. In these games it's the other way around. With the network both versions create 1.87 timelines per game, and with the hand-written evaluation alone the version with averaged material creates 0.23 more per game (1.72 against 1.49, $p < 10^{-30}$ after the correction).

I don't think this contradicts Section 17.9. A piece on one of several boards is worth less, but all of Kairos's other weights were fitted together with material added up, and its timeline terms may already correct for the sum. Changing one term without fitting the others again breaks that balance. So these games say that this one change doesn't make Kairos better, and not that a sum is the right way to count. Only an engine whose weights were fitted with an average, as Fractal's are, could show whether an average plays better.

One more result is exploratory. Without its timeline weight Kairos also creates more timelines, 0.26 more per game with the network and 1.14 more without it. Without the network most of the extra ones come when its own score is level, where it creates a timeline with 17% of its actions instead of 3%. So in Kairos the timeline weights mostly hold the engine back from branching.

There are limits here too. With the network, 75% of the evaluation is untouched by the switches. Without it, a small correcting network still reads the number of timelines, so the first switch doesn't remove every timeline term. Averaging covers only the boards that can move, and all of these games are Kairos against itself at one strength.

## 17.11 The same experiment in normal chess

All of this could still come from my method. A side without its Rook starts with a random opening, plays against a copy of itself, and Rooks develop late in normal chess too. If Rooks look cheap whenever I measure like this, the result says nothing about 5D Chess. So I repeated three of the experiments in normal chess with the engine Stockfish (Stockfish Developers, 2026), again with a plan written before the games that count.

- **N**, a piece missing from the start, with the same 22 cases and the control (46,000 games per level).
- **NS**, a Rook against a Bishop or a Knight in one game, as in run S (34,000 games per level).
- **NM**, a piece taken in the middle of the game, as in run M with one timeline, from 2,000 positions (23,390 games per level).

The openings have four random moves, are close to even and leave the square of the piece alone, as before. The number of positions per move also varies by 15%. Each run was played at 100, 1,000 and 10,000 positions per move. Stockfish is so strong that at 10,000 a side that starts without a Rook, a Knight or a Bishop scores less than 0.1%, and near zero a few games decide the cost, so pieces can't be compared there. A small pilot had shown this, and the plan therefore made 100 positions the main level for N and NM. In NS both sides have the same number of pieces, so its main level is 10,000, the same as in run S.

**Table 30.** The same experiments in 5D Chess (Kairos) and in normal chess (Stockfish), with 95% intervals. The first four columns are in Bishops, the last two in Elo. NS is the difference between a Rook and the other piece in one game.

| | Rook, missing | Knight, missing | Rook, mid-game | Knight, mid-game | Rook minus Bishop, one game | Rook minus Knight, one game |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|
| 5D Chess, 10,000 positions | 0.56 (0.51 to 0.62) | 0.94 (0.88 to 1.02) | 0.62 (0.55 to 0.68) | 0.94 (0.86 to 1.02) | −60 (−66 to −54) | −49 (−55 to −43) |
| Normal chess, 100 positions | **1.17 (1.12 to 1.23)** | 0.90 (0.86 to 0.94) | **1.24 (1.15 to 1.33)** | 0.89 (0.83 to 0.96) | +64 (59 to 69) | +92 (86 to 97) |
| Normal chess, 1,000 positions | 1.19 (1.13 to 1.24) | 0.87 (0.83 to 0.91) | 1.21 (1.12 to 1.30) | 0.86 (0.81 to 0.93) | +146 (140 to 151) | +209 (203 to 215) |
| Normal chess, 10,000 positions | too close to 0% | too close to 0% | too close to 0% | too close to 0% | **+270 (263 to 276)** | +444 (435 to 453) |

In normal chess the order is the usual one. A Rook costs more than a Bishop and more than a Knight, whether it's missing from the start, taken in the middle of the game or put against the other piece in one game. All six main tests pass, the weakest with $p < 10^{-8}$ after Holm's correction. In 5D Chess the same tests have the opposite sign. At 10,000 positions the runs with a missing piece say very little, as expected. The Rook costs 138 Elo more than the Bishop from the start (23 to 253) and 94 less in the middle of the game (300 less to 112 more).

So random openings, an engine that plays itself and Rooks that develop late don't make a Rook cheap on their own.

The clearest comparison is the last one, since both runs had 10,000 positions per move and the scores don't come near 0%. With the same number of pieces on both sides, a Rook is worth 60 Elo less than a Bishop in 5D Chess and 270 more in normal chess. It also doesn't depend on castling, because a Rook on the square of a Bishop, which leaves castling as it was, still gains 206 Elo.

The sizes need some care. A Rook at 1.17 to 1.24 of a Bishop is close to the 1.14 of Kaufman's odds games, but far below the usual $\frac{5}{3}$, and the Queen gets only 1.46 to 1.84 instead of 3. These sides score between 0.2% and 8%, and I think that the log-odds squeeze the large pieces together there. So the method finds the order in normal chess and not the usual sizes, and a value in Bishops shouldn't be compared directly with the 1, 3, 3, 5, 9 of the books. At level B in 5D Chess the sides without a Rook, a Knight or a Bishop score between 24% and 42%, so the squeeze should be weaker there, but I can't rule it out.

There is one more limit. The two games were played by two engines. Stockfish learned what pieces are worth in normal chess, and Kairos learned it in 5D Chess, so a part of the difference could belong to the engines. Two results speak against this being all of it, since Kairos with the values of normal chess still plays worse without a Bishop than without a Rook, and so does ftxi, which has no piece values (Section 17.7).

## 17.12 Do the measured values make Kairos stronger?

If my values describe the pieces well, an engine could use them. I took Kairos as in run X, without its networks and without any term about a single kind of piece, and gave one side a new list of piece values. The other side had 1, 3, 3, 5 and 9. In every list the Pawn is 1 and the Knight, the Bishop and the Rook add up to 11, so only the way they share the value changes. Each list played 4,000 games at 10,000 positions per move, and the two main tests, for the values from results and from moves on real boards, were fixed before.

**Table 31.** Kairos with a list of piece values against Kairos with 1, 3, 3, 5 and 9, in Elo with 95% intervals.

| Where the values come from | Knight | Bishop | Rook | Queen | Elo |
|:--|:--:|:--:|:--:|:--:|:--:|
| **Results, a missing piece at level B** | 4.14 | 4.40 | 2.46 | 15.44 | **−1 (−11 to 10)** |
| **Moves on real boards** | 4.87 | 4.06 | 2.07 | 10.88 | **+1 (−10 to 12)** |
| Forum post | 4.23 | 4.23 | 2.54 | 12.69 | +24 (14 to 34) |
| Kairos's own fitted values | 2.76 | 5.12 | 3.12 | 8.13 | +12 (2 to 23) |
| Results, with the Queen at 9 | 4.14 | 4.40 | 2.46 | 9 | +15 (5 to 25) |

Neither of my lists plays better than the values of normal chess. So the cost of a missing piece isn't a number that can simply be put into an engine. What a piece costs over a whole game and what an engine should think about it at every move are two different questions, and the other weights of Kairos were fitted together with its own values.

The other three lists are exploratory. All of them gain a little, the most the one from a forum post. My values from results do better with a Queen at 9 than at 15.44, by about 16 Elo, so the expensive Queen may be what spoils them. All five lists put the Rook below the Bishop, so these games can't show that a cheap Rook is what helps, and a new run would have to confirm the gains.

# 18. Geometry against reality

I can finally put everything next to each other. To avoid the problem with the Pawn as a unit, I express everything in Bishops.

**Table 32.** All of the values in this paper compared with a Bishop.

| Where the number comes from | Knight | Rook | Queen |
|:------------------------------|:--:|:--:|:--:|
| Normal chess | 1.00 | 1.67 | 3.00 |
| *Opinions and engines* | | | |
| Forum post | 1.00 | 0.60 | 3.00 |
| MageAI-5D | 1.00 | 0.75 | 3.00 |
| cwmtt | 0.90 | 0.60 | 2.40 |
| Fractal, starting values | 0.89 | 0.78 | 2.67 |
| Kairos, tuned | 0.54 | 0.61 | 1.59 |
| ftxi, trained | 0.45 | 0.20 | 1.68 |
| *Moves on empty boards* | | | |
| Standard example, 5 timelines | 0.62 | 0.64 | 2.67 |
| The same, stood still | 0.62 | 0.47 | 2.50 |
| Shapes from human games | 0.58 | 1.12 | 2.62 |
| Shapes from Kairos games | 0.65 | 1.11 | 2.69 |
| *Moves on real boards* | | | |
| Human games | 1.11 | 0.46 | 2.85 |
| Kairos games | 1.20 | 0.51 | 2.68 |
| *Estimated from results, one timeline* | | | |
| Kairos games | 0.80 (0.67 to 0.94) | 0.51 (0.30 to 0.72) | 2.84 (2.25 to 3.55) |
| Kairos games not used before | 0.92 (0.80 to 1.05) | 0.65 (0.48 to 0.82) | 2.69 (2.09 to 3.39) |
| Human games | 0.60 (−0.17 to 1.54) | 1.47 (0.38 to 5.40) | 0.64 (−1.10 to 3.06) |
| *Missing from the start* | | | |
| Kairos, 10,000 positions per move | 0.94 (0.88 to 1.02) | 0.56 (0.51 to 0.62) | 3.51 (3.26 to 3.79) |
| The same, without the neural network | 0.77 (0.72 to 0.83) | 0.59 (0.54 to 0.64) | 2.27 (2.12 to 2.43) |
| Kairos with equal values | 0.95 (0.88 to 1.03) | 0.77 (0.70 to 0.84) | 2.96 (2.75 to 3.18) |
| Kairos with the values of normal chess | 0.94 (0.87 to 1.02) | 0.74 (0.68 to 0.81) | 2.84 (2.64 to 3.06) |
| ftxi, one second per move | 0.50 (0.35 to 0.67) | 0.65 (0.49 to 0.84) | 3.05 (2.61 to 3.62) |
| ftxi, faster copy | 0.79 (0.63 to 0.98) | 0.74 (0.58 to 0.92) | 2.97 (2.55 to 3.49) |
| *Taken away in the middle of the game, Kairos* | | | |
| One timeline | 0.94 (0.86 to 1.02) | 0.62 (0.55 to 0.68) | 2.82 (2.58 to 3.09) |
| Two or more timelines | 1.01 (0.86 to 1.19) | 0.45 (0.33 to 0.58) | 3.42 (2.99 to 4.00) |

Let me go through it from the bottom up.

The Rook is the clearest case. In every method that uses the results of engine games it's worth clearly less than a Bishop (Table 32). On real boards it also has about half as many moves as a Bishop, 0.46 in human games and 0.51 in Kairos games. On empty boards of the same shapes it would have 1.12 times as many. So it's neither the geometry of the board nor the extra dimensions as such that make the Rook weak. It's the fact that everything stands in its way, and about 40% of that is the Rook itself, one turn earlier. The regression also gives the Rook 0.51 of a Bishop, the same as its moves in Kairos games. That exact match is certainly partly luck, because its interval goes from 0.30 to 0.72, but the two numbers come from completely different calculations. One never looks at who won, and the other never looks at a single move. This is only true for the average Rook though, and the moves can't explain why the h-Rook is worth so much more than the a-Rook.

For the Queen, empty boards, real boards and the regression all agree that it's worth somewhere between 2.5 and 3 Bishops, and the same holds in normal chess. Starting without it costs between 2.3 and 4.3, depending on the level, and losing it in the middle of the game 2.8 to 3.4, so that part is less certain. The two engines have 1.6 to 1.7, which looks low compared with everything else in the table.

The Knight is the piece for which mobility works the worst. On real boards the Knight has the most moves of the three, about 1.1 to 1.2 times as many as the Bishop, but its value is between 0.8 and 0.95 of a Bishop for Kairos, and between 0.5 and 0.8 for ftxi. So a Knight's move is worth less than a Bishop's. My first idea was that a Bishop attacks along a whole line, so it's dangerous from far away, also from another timeline or from several turns later.

I could check this idea. I took the 6,000 positions of Section 17.8, from the middle of different Kairos games, where the player to move has a Rook, a Knight and a Bishop on the same board, and I counted how many of their moves lead to a check, and how many attack two pieces at once that aren't Pawns.

**Table 33.** What one piece can do on average. "Safe" means that no piece on the new board attacks it there.

| Timelines | Piece | Moves | Moves with check | Safe ones | Moves that attack two pieces | Safe ones |
|:--|:--|:--:|:--:|:--:|:--:|:--:|
| 1 | Rook | 1.96 | 0.01 | 0.00 | 0.04 | 0.00 |
| | Knight | 9.18 | 0.30 | 0.02 | 1.39 | 0.12 |
| | Bishop | 6.07 | 0.14 | 0.01 | 0.90 | 0.18 |
| 2 | Rook | 3.26 | 0.04 | 0.01 | 0.09 | 0.01 |
| | Knight | 10.67 | 0.85 | 0.12 | 2.48 | 0.43 |
| | Bishop | 8.36 | 0.36 | 0.05 | 1.36 | 0.26 |
| 3 or more | Rook | 2.51 | 0.03 | 0.01 | 0.07 | 0.01 |
| | Knight | 11.80 | 0.72 | 0.10 | 2.54 | 0.44 |
| | Bishop | 7.47 | 0.27 | 0.04 | 1.12 | 0.22 |

My idea was wrong, or at least it isn't the main reason. The Knight gives check and attacks two pieces about twice as often as the Bishop, also from other boards. Only one number goes the other way, which is that with one timeline a Bishop has more *safe* double attacks (0.18 against 0.12). So counting threats doesn't help the Bishop, and it makes the question harder. What is left is that a Bishop in 5D Chess isn't stuck on one colour anymore, as Section 10 showed, so it has lost the weakness that keeps it equal to the Knight in normal chess. I can't prove that this is the reason.

For the Rook, the table shows the same as everything before. A Rook gives check with one move in a hundred positions or less as long as there is one timeline.

This could also explain a part of the disagreement between the two engines. Whether the Rook is above or below the Knight depends on the number of timelines (Table 6), on the stage of the game (Table 16) and on how positions are chosen (Table 15), and the two pieces are close enough that all of this matters. An engine that was fitted mostly to long games with one timeline could easily end up with a different order than one fitted to short games with many.

So the Knight and the Queen end up close to their places in normal chess, at least for Kairos, and the Rook doesn't. My best explanation is that the Rook needs open lines, and in 5D Chess even the past is crowded. The next section turns this into numbers.

# 19. The value of each piece

Section 18 put every method next to each other. Here I try to answer the question of the title as directly as I can, and then follow the value of a piece through the things that change it, the strength of play, the number of timelines, the board it stands on, its square and the stage of the game. Runs W, Y and Z each had their own plan written before the games.

## 19.1 One number for each piece

If I have to give one number for each piece, I take the main level of the games without a piece (level B). Nobody chose to lose those pieces, the plan was fixed before the games, and the regression on games it had never seen agrees with it, as their intervals overlap for every piece. Then the Rook is worth 0.56 of a Bishop, the Knight 0.94 and the Queen 3.51. On the scale of normal chess, where a Bishop is worth 3, that is about 1.7 for the Rook, 2.8 for the Knight and 10.5 for the Queen. The Pawn has no single value, as at level B it costs half a Bishop on the f-file and less than nothing on the a- and d-files (Table 24), and about a third of a Bishop on average in the regression.

Over all methods that measure results in engine games with one timeline, the Rook lies between 0.49 and 0.77 of a Bishop, the Knight between 0.50 and 1.09 and the Queen between 2.3 and 4.3. The Rook is below the Bishop in every one of them. The human games are the one exception, with the Rook at 1.47 Bishops, but their interval runs from 0.38 to 5.40, so they can't say which piece is worth more. It is below the Knight in every method with Kairos, but not for ftxi, which in a balanced game even puts it 6 Elo above the Knight. So the order Rook below Bishop is the most certain result of this paper, the order Rook below Knight is a result for Kairos, and the sizes are values at a given strength and number of timelines, as the next sections show.

## 19.2 The strength of play

**Table 34.** The same pieces at different strengths of play, in Bishops with 95% intervals, and the difference in Elo when one side has a Rook in place of a Bishop or a Knight (Section 17.4).

| Engine and search per move | Rook | Knight | Queen | Rook minus Bishop, one game | Rook minus Knight, one game |
|:--|:--:|:--:|:--:|:--:|:--:|
| *Missing from the start* | | | | | |
| Kairos, 1,000 positions (A) | 0.49 (0.40 to 0.59) | 0.95 (0.84 to 1.07) | 4.29 (3.88 to 4.77) | | |
| Kairos, 10,000 positions (B) | 0.56 (0.51 to 0.62) | 0.94 (0.88 to 1.02) | 3.51 (3.26 to 3.79) | −60 (−66 to −54) | −49 (−55 to −43) |
| Kairos, 100,000 positions (D) | 0.64 (0.60 to 0.69) | 0.93 (0.88 to 1.00) | 3.75 (3.44 to 4.08) | −91 (−97 to −85) | −62 (−68 to −56) |
| ftxi, 1 second (F2) | 0.65 (0.49 to 0.84) | 0.50 (0.35 to 0.67) | 3.05 (2.61 to 3.62) | | |
| ftxi, 1 second, faster copy (F3) | 0.74 (0.58 to 0.92) | 0.79 (0.63 to 0.98) | 2.97 (2.55 to 3.49) | −18 (−23 to −13) | +6 (1 to 11) |
| *Taken in the middle of the game, one timeline* | | | | | |
| Kairos, 10,000 positions (M) | 0.62 (0.55 to 0.68) | 0.94 (0.86 to 1.02) | 2.82 (2.58 to 3.09) | | |
| Kairos, 100,000 positions (M2) | 0.64 (0.53 to 0.77) | 1.09 (0.94 to 1.28) | 2.81 (2.26 to 3.45) | | |

With more search (Table 34) the Rook's share of a missing Bishop rises for both engines, from 0.49 to 0.64 for Kairos, while in a balanced game Kairos's Rook falls further behind (Section 17.4). In the middle of the game ten times more search changes the Rook by only 0.02 and moves the Knight from 0.94 to 1.09. The Knight stays close to one Bishop for Kairos at every level, and the Queen moves around without a clear direction. So no strength changes the order of the Rook and the Bishop, and none of Kairos's levels changes the order of the Rook and the Knight. The sizes change, though, by up to a third, so every number in this paper is a value at one strength of play.

## 19.3 The number of timelines

Section 17.9 found that a piece taken from one board is worth much less when there are more timelines. Run W repeats this on 16,000 positions from Kairos games that no experiment had used before, which I describe in the next section. It takes the piece from the last board only, as a capture does, so I compare it with the same kind of removal in runs M and M2 (Figure 14). With one timeline a Rook, a Knight and a Bishop cost 160 Elo on average in run W, against 169 in run M. With two timelines they cost 0.61 of that, against 0.33 in run M and 0.43 in run M2, and with three or more 0.26, 0.26 and 0.22.

![**Figure 14.** The mean cost of a Rook, a Knight and a Bishop taken from the last board of a timeline, by the number of active timelines, as a share of the cost with one timeline, with 95% intervals (Fieller's method). The dotted line is what an average per board predicts. In the last group that is the mean of one over the number of timelines, 0.29 for the positions of run W and of run Y alike. The black line is run Y again, with a starting advantage of its own for every position (Section 17.9).](figures/fig_where_timelines.png)

So with three or more timelines all three runs agree. The first step doesn't. In run M it was steeper than one half, and in run W a little less steep. With two timelines a piece cost 56 Elo in run M and 97 in run W, while with one timeline and with three or more the two runs agree. To find out why, I played one more set of games, run Y, with its plan written before the games (Appendix B).

Part of the gap comes from the rules that chose the positions. Run M only used boards where the player had a Rook, a Knight and a Bishop at the same time, while run W only needed one of them. Run M also kept positions where the other timeline was a board that must be moved on too, and run W left them out. In run Y I drew 21,645 new positions with two timelines (21,642 with usable scores after protocol errors) by one rule, from M's pool of games and from the games that no experiment had used, and took one piece of each kind that was on the board. Where the other timeline didn't have to be moved on, a piece on a board with all three kinds cost 36 Elo less than on the other boards (26 to 47). Where the other timeline had to be moved on too, a piece cost 11 Elo less than where it didn't (1 to 21). So a piece is worth more when fewer pieces are left around it, and when its board is the only one that must move.

The rest was chance. When I played M's and W's own positions again on the same night, the gap between them fell from 45 to 21 Elo, and in run Z, which repeated both runs exactly, three times each, it was 25. Nothing in the setup of the two runs explains the difference, and with both rules applied to both sets the gap that is left isn't different from zero (10 Elo, −5 to 25, exploratory). Appendix B has the details.

So the first step has one size once the positions are chosen by one rule. In the new positions of run Y a piece cost 155 Elo with one timeline, 80 with two and 44 with three or more. That is 0.51 of the first with two timelines (0.48 to 0.55) and 0.28 with three or more (0.26 to 0.31), where one over the number of timelines gives 0.5 and 0.29. The two pools of games agree with one timeline and with two (1 and 2 Elo apart), and with three or more the new games give a piece 9 Elo more (1 to 17). These shares are measured on average scores. With a starting advantage for every position they are 0.64 to 0.84 and 0.48 to 0.68 (Section 17.9), so the cost falls in every version, but its speed depends on the scale.

**Table 35.** The Rook and the Knight in Bishops, taken from the last board of a timeline that their owner must move on, with 95% intervals.

| Timelines | Rook, run M | Rook, run W | Knight, run M | Knight, run W |
|:--|:--:|:--:|:--:|:--:|
| 1 | 0.64 (0.57 to 0.71) | 0.65 (0.57 to 0.74) | 0.86 (0.78 to 0.94) | 0.93 (0.83 to 1.04) |
| 2 | 0.18 (0.01 to 0.33) | 0.46 (0.34 to 0.60) | 0.83 (0.66 to 1.03) | 0.96 (0.78 to 1.17) |
| 3 or more | 0.46 (0.25 to 0.67) | 0.82 (0.52 to 1.31) | 1.05 (0.81 to 1.37) | 1.02 (0.63 to 1.64) |

The order of the pieces held on the new games. With two or more timelines, the Rook costs 37 Elo less than the Bishop (23 to 50) and 34 less than the Knight (20 to 49). These were the two tests of run M that I had fixed to be repeated before the games, and both pass ($p = 3.1 \times 10^{-7}$ and $3.9 \times 10^{-6}$ after Holm's correction). With one timeline the two runs agree almost exactly (Table 35), and with more timelines run W gives the Rook more, though its intervals are wide. The Knight comes out close to one Bishop everywhere. In run Y, with one rule for every number of timelines, the Rook is 0.65 of a Bishop with one timeline (0.61 to 0.69), 0.53 with two (0.49 to 0.57) and 0.49 with three or more (0.42 to 0.58), and the Knight 0.89, 0.96 and 1.16.

## 19.4 The board it stands on

With several timelines a player has three kinds of boards. On some the player must move, because they hold the Present (Section 2.3). On others the player may move but doesn't have to, because their own tip is already ahead of the Present. And on the rest the opponent moves next. Section 17.9 only ever took a piece from the first kind. Run W takes one Rook, Knight or Bishop at random from each kind of board that the position has, and I fixed before the games that it would compare the boards with two tests, each with the three pieces counted equally and both groups of timelines equally, with Holm's correction over these two and the square test of the next section. The positions come from the 47,105 standard-start holdout games of Section 16.2 that had Kairos's own evaluations and weren't in the pool of runs M and M2 (a wider set than the 46,530 decisive games that kept at least one quiet single-timeline position in Table 14), one position per game, at 10,000 positions per move.

On a board its owner must move on, a piece costs 70 Elo. On a board where the opponent moves next it costs 50, and on a board where its owner only may move, 32. Both differences pass. A piece costs 20 Elo more on a board that must be moved on than on one where the opponent moves next (12 to 27, $p = 2.6 \times 10^{-7}$ after the correction), and 38 Elo more than on one that may be moved on (29 to 46, $p = 1.3 \times 10^{-18}$). The positions with each kind of board aren't the same, so I also compared the boards within the same positions, which is exploratory. A piece on a board that must be moved on costs 29 Elo more than one on a board that may be with two timelines (13 to 43) and 39 more with three or more (31 to 46), and 28 and 27 more than on a board where the opponent moves next.

![**Figure 15.** Run W, the cost of taking a piece from the last board of a timeline, by the kind of board, with 95% intervals. Note the different scales of the two panels.](figures/fig_where_board.png)

Looking at each piece on its own is exploratory (Figure 15). With two timelines, the Knight and the Bishop lose about half of their cost on a board that may be moved on, while the Rook costs about the same on every board, 56 to 69 Elo. With three or more, a piece on a board that may be moved on costs nothing that I can measure, 0 to 5 Elo, and the same is true for the Rook on a board where the opponent moves next. The Knight and the Bishop keep part of their cost there, 34 and 24 Elo. A board that may be moved on is a board that its owner can leave alone, so a piece there often has nothing to do. On a board where the opponent moves next, a piece can still be attacked or still defend, and this may be why it keeps more. I didn't test this explanation.

So a piece doesn't have one value even on a given turn. Its board can matter as much as its kind, since with three or more timelines a Bishop on a board that may be moved on costs less than a Rook on one that must be. A way of counting material that gives every board the same weight, whether it adds or averages, misses this.

## 19.5 The square it stands on

The third test asked whether a piece in the centre (the 16 squares from c3 to f6) is worth more than one on the rim (the 28 squares on the edge), on boards that must be moved on. Rooks are almost never in the centre, so I compared the two within each piece and number of timelines and weighted each comparison by the number of positions behind it. I fixed this weighting before the games, after testing the script on invented results had shown that equal weights let a handful of central Rooks decide the test. A piece in the centre costs 53 Elo more than one on the rim (38 to 67, $p = 3.7 \times 10^{-12}$ after the correction), so the centre matters in 5D Chess as it does in normal chess. The Knight and the Bishop also cost more in the centre than on the rim, for every number of timelines, when each position has its own starting advantage as in Section 17.9.

**Table 36.** Run W, the cost in Elo of a piece taken from a board that must be moved on, by its square, with 95% intervals, each followed by the number of positions.

| Timelines | Piece | Centre | Between | Rim |
|:--|:--|:--:|:--:|:--:|
| 1 | Rook | 150 (20 to 280), 27 | 225 (103 to 346), 41 | 120 (106 to 134), 2,385 |
| | Knight | 197 (176 to 217), 1,325 | 174 (136 to 212), 381 | 123 (95 to 150), 618 |
| | Bishop | 230 (195 to 266), 452 | 220 (190 to 250), 689 | 159 (140 to 178), 1,365 |
| 2 | Rook | 64 (−11 to 139), 70 | 60 (−6 to 125), 122 | 55 (41 to 69), 2,134 |
| | Knight | 126 (102 to 150), 876 | 125 (85 to 164), 332 | 90 (56 to 125), 441 |
| | Bishop | 171 (138 to 204), 477 | 127 (100 to 154), 619 | 93 (71 to 115), 925 |
| 3 or more | Rook | 66 (−4 to 135), 80 | 54 (−3 to 110), 95 | 35 (23 to 47), 2,267 |
| | Knight | 32 (11 to 54), 813 | 101 (60 to 142), 302 | 34 (10 to 57), 511 |
| | Bishop | 89 (51 to 127), 351 | 67 (39 to 94), 466 | 22 (5 to 40), 1,110 |

Table 36 also shows where the pieces stand. With one timeline, 97% of the Rooks are on the rim, while most Knights are in the centre. This is the Rook's problem from Section 14 seen from another side, as a Rook that stands where it started has nothing to do. The Knight and the Bishop gain about the same from the centre with one timeline, and the Bishop gains the most with more. The one odd row is the Knight with three or more timelines, which costs the least in the centre. I have no reason to expect this, and with nine rows some of them will be odd by chance.

A piece in the opponent's half of the board also costs 53 Elo more than one in its own half (34 to 71), compared in the same way. This was exploratory, and it overlaps with the centre, since a piece that has left its own half has usually left the rim too.

## 19.6 The stage of the game

With one timeline, the cost of a piece hardly depends on how far the game is. In run W the mean of the three pieces is 163 Elo after 8 to 19 actions, 151 after 20 to 39 and 155 after 40 or more, and in run M it stayed between 181 and 226 Elo across actions played (and between 181 and 217 across actions left, Section 17.9). With more timelines it rises. With two timelines run W gives 42, 83 and 113 Elo for the same three stages, and with three or more 20, 22 and 50. Run M, where the piece was taken with its past, shows the same rise when the positions are sorted by the number of the action. Leaving out the smallest groups, it goes from 42 to 92 Elo with two timelines and from 42 to 60 with three or more. Both checks are exploratory. The pieces don't all behave the same, though. With one timeline after 40 or more actions, run W's Rook cost 194 Elo against 145 for the Bishop and 125 for the Knight, and in run M after 36 to 50 actions the Rook came close to the minor pieces (202 against 237 and 208). These groups are small, 108 to 189 positions in run W, and the Rook isn't significantly above either piece there ($p = 0.2$ and $0.095$), but it fits the strategy guide's late Rook (Section 14.3) and suggests that on one timeline the Rook's low value belongs to the opening and middle game. A timeline that was created early has had time to fill up, so a piece there may matter more than one in a new timeline that its owner had to fight for. I haven't tested this.

## 19.7 What the answer is, and how sure I am

The answer to the question of the title has several parts.

The most certain one is the order. A Rook is worth less than a Bishop in every method that uses real boards and enough games to tell, at every strength, with every number of timelines and on the new games, and it's worth less than a Knight in every method with Kairos. If one number is needed for each piece, it's the one in Section 19.1. For the Rook and the Knight it also fits the middle of the game with one timeline, where runs M and W give similar values (Table 35).

The sizes depend on four things. They depend on the strength of play, by up to a third (Section 19.2). They fall with the number of timelines, to a half with two and to 0.28 with three or more on the scale of average scores, and more slowly when each position has its own starting advantage (Section 19.3). They depend on the board, as a piece on a board that must be moved on is worth about twice as much as one on a board that may be (Section 19.4). And they depend on the square, as a piece in the centre costs 53 Elo more than one on the rim (Section 19.5).

Every number in this section comes from games of Kairos against itself, runs W and Y at one strength only. The board and the square of a piece aren't chosen at random. Only the piece on them is taken away at random, so a cost is the effect of losing that piece, but a central piece may also stand in a different kind of position than one on the rim. 181 of the 16,000 positions in run W leave the player in check once the piece is gone. They cost much more, 344 Elo on average, but they are too few to change the tests. Protocol errors ended 82 of the 105,348 games (0.08%), which were left out, in run Y 275 of 410,968 (0.07%), and in run Z 511 of 776,110 (0.07%). Everything I called exploratory was looked at after the results and should be read as a lead and not as a finding.

# 20. What I can't claim

Some weaknesses are serious enough that they belong here and not in a footnote.

The most important one is that most of the results come from one engine. Kairos has its own opinions about pieces, and those influence which positions appear and how it plays without a piece. The games with a missing piece remove the problem of sacrifices, but they still say what a piece is worth *to the engine that plays*. Changing Kairos's piece values and a second engine show that the Rook below the Bishop doesn't depend on those opinions, while the Rook below the Knight and the size of the gap on the King's side do (Section 17.7). The d-Pawn depends on whether the engine finds one attack (Section 17.6). ftxi is also much weaker than Kairos, and its values still move with its speed, as the Knight rose from 0.50 to 0.79 of a Bishop when a faster build gave it more playouts per move (Section 17.7). Runs E and X change Kairos's piece values, but they keep its search, its other weights and its choice of openings that it scores as even. In every run an engine plays against itself, which can make differences in Elo larger than they would be against other opponents. This changes the size of the costs more than their order. A third engine, Fractal, would have been the natural next check, but it has no trained evaluation yet, its starting values already put the Rook below the Bishop, and in its author's own test most games on the standard board didn't finish, so I didn't use it.

The second is that the values in Section 16 describe games and don't prove anything about causes. I looked at games that happened, where players chose their own trades and sacrifices. With one timeline this problem is smaller, and the Rook came out almost the same when the piece was missing for no reason. For several timelines the experiment in the middle of the game is now such a check, and it shows that the regression's values with three or more timelines fall much too fast (Section 16.5).

The third is that I chose to focus on one timeline partly after I had seen the results, as I wrote in Section 16.2. I have since repeated that fit once on games it had never seen, with the tests fixed in advance, and the order of the pieces held, though the sizes moved. The main tests of every run in Section 17 and of runs W, Y and Z in Section 19 were fixed before the games were played, so they don't have this problem, but everything else in that section is exploratory. That includes the check by the stage of the game in Section 17.9 and the counts of moves in Section 17.8, which I did after I had seen the results.

The fourth is that my comparison with normal chess uses two engines. The same experiments in normal chess give the usual order of the pieces (Section 17.11), so the method alone doesn't make the Rook cheap. But they were played by Stockfish and not by Kairos, at other scores and mostly with fewer positions per move, so I can say that the sign is different and not exactly how much of the size comes from 5D Chess.

The games with a missing piece have their own limits. The piece is missing from the first move, so it's the value for the whole game and not for the moment when a piece is usually lost. The openings are random and not what a good player would choose. Elo points also don't add up perfectly, so "0.56 of a Bishop" compares two costs, and it doesn't mean that two Rooks can be given for one Bishop. At the slowest level, 819 of the 46,000 games (1.8%) had to be left out because the engine stopped answering. If I count all of them against my result, the Rook still costs 54 Elo less than the Bishop and 33 less than the Knight, and its value rises to 0.73 of a Bishop. In run S2, 515 of the 34,000 games (1.5%) were left out because an engine didn't answer in time, most of them with a Rook on g1. Counting each of them as a loss for the side that timed out, or as a draw, changes the main tests and the comparison with run S by 2.3 Elo or less, and all of them still pass. The engines also get a fixed number of positions per move, so a side with fewer pieces, which has fewer moves, might look deeper. The games record the depth of every search. At level B over the first ten moves of each side, the side without a Rook, Knight, Bishop or Queen searched 0.06 to 0.11 plies *less* deep than its opponent. Over the whole game, the depth is practically equal for a missing Rook, Knight or Bishop ($+0.01$ to $+0.02$ plies per game), while a side without its Queen searches $0.16$ to $0.19$ plies *deeper* than its opponent. So fixed search budgets don't favour the Rook, Knight or Bishop against each other, though they slightly soften the Queen's cost over the full game.

The positions in the middle of the game come from Kairos's own games, and in runs M and M2 the piece was always taken from a board that its owner must move on. Run W took pieces from the other boards too, but at one strength only, and a board or a square isn't given to a piece at random (Section 19.7). Run Y, which settled the size of the first step, also used one strength. At M2, 1.1% of the games ended in an error of the engine and were left out.

The published games were also fast. According to the description of the data set, Kairos had roughly 10 seconds for a whole game plus a little extra for each move, and its author writes that "self-play at bullet speeds undervalues material" (Sissala, 2026a). In Section 17.4 the pieces did cost more Elo when the engine calculated more, so this seems to be true, but it changed the order of the pieces only a little.

The human games are too few. They agree very well with the Kairos games about how many moves the pieces have, but about values they say nothing precise.

I didn't use the ratings of the players either. Most human games don't have them, so a stronger player who is also good at winning material makes the pieces look more valuable than they are.

Some planned steps are still missing. I didn't count which moves are illegal because of check, the worst-board measure used the simple minimum, and I repeated the margins of error with a second method only for two of the models (Appendix B).

Two results changed while I worked on this paper. I first had the timeline weight of Kairos at 0.95 Queens, because I had missed that one timeline changes the difference by two (Section 3.3). And I first read the change of sign in Table 18 as a fact about timelines, although it comes from leaving out the end of the games (Section 16.6).

# 21. What has to be done next

## 21.1 What a timeline is worth

Section 16.6 now uses only the past, but it still can't tell a timeline that is worth something from a sign that one player has just escaped. Section 17.10 showed that Kairos's timeline weight matters in play, so an engine can't simply ignore timelines, but that still isn't a value. A value needs starting positions in which one side already has an extra timeline, played from both sides like the games without a piece, so that the cost of a timeline can be put next to the cost of a Bishop.

## 21.2 Rook against Bishop at higher strength

With ten times more search, Kairos's ratio of missing pieces moves the Rook towards the Bishop, from 0.56 to 0.64, but in a balanced game its gap to the Bishop grows, even in Bishops (Section 17.4). Now that all 46,000 games of level D are played, chance is no longer a good explanation for either. The two probably measure different things. A piece missing from the first move changes the whole game, while a piece on a different square may matter most in the opening, where a shut-in Rook is worst. To separate them, a Rook and a Bishop should be exchanged in the middle of real games, where neither starts shut in, at both strengths.

## 21.3 The d-Pawn with perfect play

The attack of Section 17.6 is often a forced mate, but it hits boards that were already played, so the side with all its Pawns can only prepare for it with its first moves, for example with a Knight that guards f7. Whether some first moves stop it, and so whether a side without its d-Pawn is better with perfect play, needs a full search of the first few moves, which is too large for my computer.

## 21.4 An engine fitted with an average

The author of Fractal argues that an engine which adds material up will branch just to copy a board on which it is winning. In Section 17.10, averaging Kairos's material didn't make it branch less or play better, but its other weights had been fitted to a sum. The fair test is to fit Kairos's hand-written weights again on its own games with the material averaged, and then let that version play the normal one.

## 21.5 Where a piece is strongest

Run W answered the coarse version of the fifth question from the introduction, with three kinds of board and three rings of squares (Sections 19.4 and 19.5). A finer answer would give a value to every piece on every square, as Gupta et al. (2023) did for normal chess with a neural network. Here it would need all four coordinates and a network that reads each board separately and then combines them, as the number of boards changes all the time. Run W also shows how to ask such a network about one piece without creating a position that can't exist, which is to take the piece from the last board only, as a capture does, and leave its past copies where they are. The same experiment with more positions per square, at a second strength and with a second engine would tell whether the board and the square matter for the game or only for Kairos.

## 21.6 Does it make an engine stronger?

Section 17.12 gave a first answer. Kairos doesn't play better with the values from this paper than with 1, 3, 3, 5 and 9. That test changed only the piece values and left the other weights as they were, and it used an engine without its networks. A fair test would fit all the other weights again around each list. The forum values, which gained 24 Elo, should also be played again on new openings, since I only looked at them on the side.

## 21.7 One engine for both games

Section 17.11 compares Kairos in 5D Chess with Stockfish in normal chess. A cleaner comparison would use one engine for both games, for example one that plays random games to the end like ftxi, so that it brings no opinion about the pieces to either of them. It would also need scores of the same size in both games, because a cost near 0% or 100% can't be compared with one near 40%.

# 22. Conclusion

I started with two engines that disagree about the Rook and the Knight, and with players who have opinions but no numbers.

For empty boards the geometry is solved, in the sense that I can write down the exact average number of moves of every piece on empty boards for a multiverse of any shape. It says that pieces which combine several axes gain the most from time and timelines, and that the Rook gains the least. It also contains something that doesn't exist in normal chess, a piece that blocks itself by standing still. A Rook that doesn't move loses the whole turn axis, and with 2 to 13 equally long timelines it then always has fewer moves than a Knight.

In real games the Rook stands still 95% of the time, and it has fewer than three moves on human boards. Its own past takes about 40% of what it loses, and other pieces take the rest. The results of engine games agree with this. The Rook is worth much less than a Bishop there, and with one timeline it recovers only slowly later in the game. On one timeline, though, the geometry of time can't be the whole reason, since even a Rook that stood still has more moves than a Knight there. In the middle game, at 10,000 positions per move, its cost follows its moves on its own board, while its moves to other boards add nothing, with one timeline or with several. Most Rooks can't move to another board at all, though, and with ten times the search such moves may start to count once the game has branched. So on one timeline the Rook is cheap mainly because it's still shut in, and in the few games that stay on one timeline past the 40th action it may even catch up. Once the game has branched, self-blocking and the crowded past keep the Rook off the other boards, and it stays the cheapest piece.

The games without a piece say the same, and they are the strongest evidence that I have, because nobody chose to lose anything. They also don't make a Rook cheap by themselves. In normal chess the same experiments give the usual order, and in a game with equal numbers of pieces a Rook is worth 270 Elo more than a Bishop there and 60 less in 5D Chess. A missing Rook costs 0.56 of a missing Bishop for Kairos, and between 0.65 and 0.77 when Kairos is told that all pieces are equal or that the Rook is the better one, or when a second engine without any piece values plays. Taken away in the middle of real games, the Rook is again the cheapest piece. And in a game where both sides have the same number of pieces, a Rook is worth 60 Elo less than a Bishop and 49 less than a Knight for Kairos, and 91 and 62 when it searches ten times more. ftxi puts the Rook below the Bishop in such games too, but 6 Elo above the Knight, so being below the Knight holds only for Kairos. The values aren't constants either. They change with the strength of play, and for the Rook against the Bishop the two kinds of games don't even agree on the direction. The question was also a bit too simple in another way. For Kairos the Rook next to the King costs more than twice as much as the other one, and a Pawn can be worth half a Bishop or less than nothing, depending on its file. The gap next to the King belongs mostly to Kairos, while a Pawn worth less than nothing comes largely from an attack through time on f7 that the missing d-Pawn opens, together with the open lines behind it.

With several timelines, the results stopped giving sensible values, and I think that this is the more important lesson. A player who is winning gives up pieces, and a player who is losing runs into the past and leaves timelines behind. If we only look at who won, a sacrificed Queen looks useless and a timeline advantage looks priceless, and at least a large part of both is an echo of an attack that was already decided. Both engines fitted their values to the results of their own games, so this could be one reason why they disagree.

Taking pieces away in the middle of the game separates the echo from the real effect. A piece on one of several boards costs less than a piece on a single board. On the scale of average scores it costs half as much with two timelines and 0.28 as much with three or more, close to one $n$-th, but part of this comes from positions that are already decided, and with a starting advantage for every position the fall is slower. So the weight of a piece falls with the number of timelines, and I can't say exactly how fast. The regression fell much faster with three or more timelines, and that part was the echo. Simply averaging the material in Kairos didn't make it play better or branch less, though, since its other weights were fitted to a sum. Its timeline weight does matter in play, as without it Kairos loses 383 Elo when it has no network to fall back on.

The last experiment asked where a piece is worth most. On games that no experiment had used, a piece costs about twice as much on a board where its owner must move as on one where they only may, and a piece in the centre costs more than one on the rim, as in normal chess. So the value of a piece depends on its board and its square as well as on its kind and the number of timelines, and the Rook stayed below the Bishop and the Knight there too.

What is needed now is a value for a timeline, from starting positions in which one side already has an extra one, a closer look at why the Rook falls further behind the Bishop in a balanced game when the engine searches more, and an engine whose weights are fitted with material averaged, to test Fractal's way of counting properly.

# Acknowledgements

I thank Jesse Sissala (FirePlank), mauer01 and fantasie of the 5D Chess Discord for sharing games, Jesse Sissala also for publishing Kairos and its data set, and the authors of ftxi, 5d-chess-js, 5dcol, Fractal and 5dc_database.

# Data and code

The code, the plans, the reports and the engine games are at https://github.com/ilyamiro/5d-chess-research. The records of the human games belong to the players and aren't published there, only the counts of pieces and moves that I made from them. The published Kairos games are in Sissala (2026b).

# References

- Barr, J., & Rao, S. (2007). The n-Queens problem in higher dimensions. *arXiv:0712.2309*.
- Bartlett, J. W., Harel, O., & Carpenter, J. R. (2015). Asymptotically unbiased estimation of exposure odds ratios in complete records logistic regression. *American Journal of Epidemiology*, 182(8), 730–736. https://doi.org/10.1093/aje/kwv114
- Beal, D. F., & Smith, M. C. (1997). Learning piece values using temporal differences. *ICCA Journal*, 20(3), 147–151. https://doi.org/10.3233/ICG-1997-20302
- Betza, R. (1996–2000). *Ideal and practical values* (Parts 1–6). The Chess Variant Pages. https://www.chessvariants.com/piececlopedia.dir/ideal-and-practical-values.html
- Beyene, J., & Moineddin, R. (2005). Methods for confidence interval estimation of a ratio parameter with application to location quotients. *BMC Medical Research Methodology*, 5, 32. https://doi.org/10.1186/1471-2288-5-32
- Cashman, C., Cooper, J., & Marquez, R. (2026). Hyper-bishops, hyper-rooks, and hyper-queens: Percentage of safe squares on higher dimensional chess boards. *Mathematics Magazine*. https://doi.org/10.1080/0025570x.2026.2630703
- Cazaux, J.-L., & Muller, H. G. (2023). *More chess & more than chess* (P. Rapoport, Ed.). Toulouse: Pionssimo.
- Droste, S., & Fürnkranz, J. (2008). Learning the piece values for three chess variants. *ICGA Journal*, 31(4), 209–233.
- Edwards, R. (n.d.). *Edo historical chess ratings: Explanation*. http://www.edochess.ca/edo.explanation.html
- Feys, F. M. V. (2026). The arithmetic of chess piece strength on the n × n board. *arXiv:2605.20229*.
- ForkKILLET (2026). *5dcol* [Computer software], commit 58448ba. https://github.com/ForkKILLET/5dcol
- ftxi (2026). *5dchess_engine* [Computer software], commit 664277d. https://github.com/ftxi/5dchess_engine
- Gupta, A., Maharaj, S., Polson, N. G., & Sokolov, V. (2023). On the value of chess squares. *Entropy*, 25(10), 1374. https://doi.org/10.3390/e25101374
- Holm, S. (1979). A simple sequentially rejective multiple test procedure. *Scandinavian Journal of Statistics*, 6(2), 65–70.
- ISaveChesspapers (2025). I've got two questions about 5D chess with multiverse and timetravel [Forum post]. Chess.com. https://www.chess.com/forum/view/chess-variants/ive-got-two-questions-about-5d-chess-with-multiverse-and-timetravel
- Kaufman, L. (1999). The evaluation of material imbalances. *Chess Life*, March 1999.
- Kaufman, L. (2021). *Chess board options*. Alkmaar: New In Chess.
- Kaufman, L. (2025, December 7). Leela odds tournament in Jerusalem. *Leela Chess Zero Blog*. https://lczero.org/blog/2025/12/leela-odds-tournament-in-jerusalem/
- Kunt, T. (2024). The n-Queens problem in higher dimensions. *arXiv:2406.06260*.
- Laskos, K. (2016, January 15). Something Hikaru said [Forum post]. TalkChess. https://talkchess.com/forum/viewtopic.php?p=656464
- MageOfficial (n.d.). *MageAI-5D* and *t0database* [Computer software and data set]. https://github.com/MageOfficial
- Muller, H. G. (2008, July 2). Piece values [Comment]. The Chess Variant Pages. https://www.chessvariants.org/index/listcomments.php?id=20006
- Muller, H. G. (2015, December 17). Comment on Sac Chess. The Chess Variant Pages. https://www.chessvariants.org/index/listcomments.php?id=31891
- Österlund, P. (2014). *Texel's tuning method*. Chess Programming Wiki. https://chessprogramming.org/Texel%27s_Tuning_Method
- Pav, S. E. (2025). Inferring piece value in chess and chess variants. *arXiv:2509.04691*.
- penteract (n.d.). *cwmtt* [Computer software]. https://github.com/penteract/cwmtt
- Pratt, P. (1799). *The theory of chess*. London: Samuel Bagster.
- Prentice, R. L., & Pyke, R. (1979). Logistic disease incidence models and case-control studies. *Biometrika*, 66(3), 403–411. https://doi.org/10.1093/biomet/66.3.403
- Rinaldi (Unciuleanu), O., & Chiru, C.-G. (2026). A mathematical framework for four-dimensional chess: Extending game mechanics through higher-dimensional geometry. *AppliedMath*, 6(3), 48. https://doi.org/10.3390/appliedmath6030048
- Silicon-Spider (2026). *Fractal* [Computer software], commit fa46067. https://github.com/Silicon-Spider/Fractal
- Sissala, J. [FirePlank] (2026a). *Kairos (5d-chess-engine)* [Computer software], commit dc02a64. https://github.com/FirePlank/5d-chess-engine
- Sissala, J. [FirePlank] (2026b). *Kairos 5D Chess games* [Data set], by FirePlank (https://github.com/FirePlank/5d-chess-engine). https://huggingface.co/datasets/PlankfullFire/kairos-5d-chess-games. Licence CC BY 4.0.
- Stockfish Developers (2026). *Stockfish 18* and *Stockfish 19* [Computer software]. https://github.com/official-stockfish/Stockfish
- Stockfish Developers (2018). *Pawn and piece values tuned at LTC* (commit cd732c08) [Computer software]. https://github.com/official-stockfish/Stockfish/commit/cd732c080b256b5cef64ad0ca2077c413788795f
- Strah Hren, V. M. (2026). *Chess engine implementation for the chess variant 5D Chess with Multiverse Time Travel* [Bachelor's thesis, University of Ljubljana]. http://hdl.handle.net/20.500.12556/RUL-187598
- SuZero-5DChess (n.d.). *5dc_database* [Data set], commit 8606f67. https://github.com/SuZero-5DChess/5dc_database
- Taylor, H. M. (1876). On the relative values of the pieces in chess. *Philosophical Magazine*, Series 5, 1(3), 221–229.
- Thunkspace (2020). *5D Chess with Multiverse Time Travel* [Computer software].
- Tomašev, N., Paquet, U., Hassabis, D., & Kramnik, V. (2020). Assessing game balance with AlphaZero: Exploring alternative rule sets in chess. *arXiv:2009.04374*.
- Tones (n.d.). *Finding the fifth dimension: A guide to 5D chess strategy* [Community guide]. Plain-text copy in Sissala (2026a), https://github.com/FirePlank/5d-chess-engine/blob/main/docs/theory/strategy_guide_tones.txt
- Williamson, J. M., Datta, S., & Satten, G. A. (2003). Marginal analyses of clustered data when cluster size is informative. *Biometrics*, 59(1), 36–42.
- Wu, S., et al. (2021). *5d-chess-js* (version 1.2.1) [Computer software]. https://gitlab.com/5d-chess/5d-chess-js
- Xu, K., Hu, W., Leskovec, J., & Jegelka, S. (2019). How powerful are graph neural networks? *International Conference on Learning Representations*. arXiv:1810.00826.

# Appendix A. Symbols

| Symbol | Meaning |
|:--|:------------------------------------------|
| $x, y, t, l$ | File, rank, full turn and timeline |
| $T$ | The turn of the last board |
| $L$ | The number of timelines, with $L_W$ created by White and $L_B$ by Black |
| $d$ | How many turns later each timeline starts in a staircase |
| $m$ | The number of axes a piece uses at once, or the number of timelines on each side of a two-sided staircase |
| $k$ | The length of a move |
| $s_l$, $n_l$ | The first turn of timeline $l$, and how many boards it has |
| $S$, $F$ | All boards that exist, and the boards that can be moved from |
| $\overline{M}$ | Mobility, the average number of moves |
| $J_\mu$, $W_\mu(k)$ | How often the board at offset $\mu$ exists, and from how many boards a piece can go at least $k$ steps that way |
| $q$, $q^*$ | The chance that a piece stood still on the last turn, and the chance at which the Rook equals the Knight |
| $\overline{K}$ | The average number of turns a piece could go straight back |
| $\beta$ | The effect of one extra piece on the logarithm of the odds of winning |
| $v$ | The value of a piece in Pawns |

# Appendix B. How the results were checked

**Formulas.** A program went through every starting square and tried every move, without using any of the formulas. I compared it with the formulas on boxes, one-sided and two-sided staircases, shapes with uneven tips, shapes where only active timelines count, and shapes with holes in them. The differences were below $10^{-11}$, which is the rounding error of the computer. The results of Section 10 were checked with a search over all reachable squares, and the self-blocking formula by placing the copy of the piece on the board and counting again. There are 34 such tests, and all of them pass.

**Proofs in Lean.** The formulas of Sections 2.4 and 4 to 12 are also proved in the proof assistant Lean 4 (`lean/`, about 6,100 lines in seven files). The tests above check chosen shapes up to rounding error, while these proofs hold exactly for every size of board and multiverse. They cover the split into a board part and a multiverse part on any set of boards, with holes, uneven tips, inactive timelines and moves forward in time, the formulas for boxes and for both kinds of staircase including their edge cases, the limits and ceilings of Section 8, the colour rules and reachable squares of Section 10 for any number of moves, and the self-blocking results of Section 11. Among them is the result that a Rook that stood still has fewer moves than a Knight exactly when there are 2 to 13 timelines, for every $T \ge 3$. They also cover the values of Section 12 taken from Feys (2026). The proofs use only Lean's own library, leave no step unproved (`sorry`), and rest only on Lean's three standard axioms, which I checked with `#print axioms` for each main theorem.

**Games.** Every game was replayed with the rules engine ftxi, so an illegal move would have stopped the program. The detection of check was tested on the final positions, where it found a check in all games that ended with checkmate and in none that ended with stalemate.

**Statistics.** Intervals for the values with one timeline were calculated a second time by drawing random samples, 2,000 resamples of games for the human data and 300 resamples of openings for the strongest Kairos versions (smaller because each Kairos fit runs over hundreds of thousands of positions). The human intervals came out nearly the same. For Kairos this gave 1.6 to 3.3 for the Knight and 0.9 to 2.6 for the Rook, compared with 1.6 to 3.3 and 0.8 to 2.7 from Fieller's method (strongest versions). The Rook was below the Knight in 95% of those samples and below the Bishop in all of them.

**Missing pieces.** All 23,000 openings were checked with the rules of Kairos, so that they are legal without the piece and no King is in check. The plan with the two main tests was written before the games, and its fingerprint (SHA-256) is stored on GitHub together with the first run. While I was working, the engine got 15 new updates, but the programs built before and after them were identical. The edited positions behind Tables 29 and 33 were compared with the originals, and in 327,490 changed boards exactly one piece was missing every time, and always the right one. The plan for runs M, E, X and K was one file written before any of their games, and the plans for ftxi (F2 and F3) were written before any of their scores were seen. For F3, the job on GitHub compared the faster copy of ftxi with the original on 101 fixed positions before any game, and every move, score and count of random games was the same. Note that `scripts/odds_more.py` (used for the later runs) omits the small finite-cluster factor $\sqrt{K / (K - 1)}$ present in `scripts/odds_main.py`, which changes standard errors by less than 0.1% on the main cells and by about 2% only in the smallest exploratory cells of Table 36 (such as the 27 central Rooks).

**The second part of level D.** The plan (`data/odds_main/PROTOCOL_D2.md`) was written after the first 11,500 games were known and before the other 34,500, and its fingerprint is in the commit message. The new games used the engine source, network and book of the first part and only openings that it hadn't reached. On their own they repeat both main tests, the Rook 75 Elo below the Bishop (61 to 90) and 60 below the Knight (45 to 74), with the Rook at 0.65 of a Bishop (0.59 to 0.70).

**Two rules.** The rules of Sections 2 and 11.1 were checked on the moves that Kairos lists. The 5,651 positions come from 150 random games of 40 actions that prefer moves through time, and for every Rook, Queen, King, Bishop and Knight that can move, a script compares the listed moves with the two rules. There was no exception (`data/rules_check/j7_j8.txt`). I then played the same 150 games in two programs that implement the rules independently and compared their complete lists of moves with Kairos's, 987,461 moves in all (`data/rules_check/outside_programs.md`). 5d-chess-js lists exactly the same moves in all 5,651 positions. 5dcol differs in 23 positions by 24 moves, none of them to another board. Fourteen are castlings on boards where one side has two Kings, because 5dcol keeps one right to castle per side and board instead of a mark on each piece, and ten are captures en passant after a Pawn had moved only one square, which 5dcol allows by mistake. So all three programs agree on both rules. Last, I replayed the human games of Section 13.1 (`scripts/human_j7_j8.py`, `data/rules_check/human_games_j7.md`). In 3,957 games that the replayer could start (3,910 replayed in full and 47 that stopped partway when it couldn't apply a move), none of the 6,889 moves of a Rook, Bishop, Queen or Princess to another board passes another piece, its own earlier copy or a missing board. Before each move I also counted the chances. A straight move back in time that the rule allows came up 27,910 times and was played 764 times (2.7%). A move that would pass the piece's own earlier copy came up 40,813 times and was never played, where the same rate would give about 1,100. This also holds in the personal archive of Section 13.1 on its own (26,855 chances, none taken), which reached me without being filtered by any engine.

**Games not used before.** The plan for repeating Table 14 (`data/holdout/PROTOCOL.md`) was written before any of the new games was chosen. Unlike the plans of the engine runs, whose fingerprints are in public commit messages from before the results, its fingerprint was recorded only in my own notes, so nobody else can check when it was written. The matches and nearly all openings are those of the first sample (1,081 of the 1,196 openings are shared, with 99.7% of the games). The same code reproduces Table 14 exactly from the old games, 47,681 games with a Rook at 0.51 of a Bishop. Of the 52,189 games chosen, 48,199 are different games, none failed to replay, and 46,530 are decisive games of the standard variant. Their mean search depth is 8.7 in the strongest group against 9.1 in the old one.

**Runs S, S2, SF and P.** All plans were written before their games, and their fingerprints are in the commit messages on GitHub. Before S and P I played 136 and 20 test games on my own computer, only to check for errors, and the score of one of the 20 was printed by mistake. Run P needed one new option in the program that plays the games, which gives the two engines different numbers of positions per move. S2 and SF share one plan. Before it I played 102 test games of ftxi and looked only at how they ended, and the comparison between two runs was checked to give exactly zero for run S against itself. In run SF one game hung, and the program that plays the games was stopped at the time limit, so 2 of the 34,000 games are missing, and 7 of the 33,998 played were left out for engine errors (5 `nobestmove with legal actions`, 1 `illegal action` and 1 `protocol` error). The plan allows this, because each group of games is played in a random order. Of the 34,000 games of S, 17 ended in a protocol error, and 68 of the 10,000 of P. These games were left out.

**The d-Pawn runs.** The plan (`data/odds_dpawn/PROTOCOL_DP.md`) was written before any game of runs DC, DN, DNX, DK, DX, DN100, DC100 and DD, and its fingerprint is in every commit message. Two switches were added to the programs, one that sets Kairos's mobility terms to zero and one that gives the second engine its own limit, and nothing else changed. Before the plan I played 48 test games of Kairos against ftxi at each of five search sizes, to choose 50 positions per move, and 20 test games with each switch. One switch, a Kairos that knows only material, spread into so many timelines that its games ended after 8 to 16 actions, so I left it out. DC repeats level C on the same program as the other runs and agrees with it, $-100$ Elo for the d-Pawn against $-92$. Two things differ from the plan. The attack on f7 and the deep searches weren't in it and are exploratory. And the plan's second test, the d-Pawn against the f-Pawn when the side without it has the mobility terms and when it hasn't, came out at $+144$ Elo (114 to 173). By the plan this would mean that the effect works through the side with all its Pawns, but the attack is played and won equally often in both cases (41% and 39% of White's games, 94% and 96% won). So the test measures how much a forced attack lifts the weaker side's log-odds, and I don't use it. Protocol errors ended 13, 16 and 16 of the 10,000 games of DC, DN and DNX, and none in DK and DX. In DN100, the same as DN with ten times the search, they ended 55 of 2,500 games (2.2%), and in DC100, the same as DC with ten times the search, 26 of 2,500 (1.0%). In DD, Kairos at 1,000,000 positions per move, an engine took too long to answer in 416 of 2,500 games (17%), and less often in games without the d-Pawn (11%) than in the others (20% to 22%), since the attack ends games early. Counting those games as draws gives $-191$ Elo for the d-Pawn, and even counting every one as lost by the side without it gives $-145$, so the sign doesn't depend on them.

**Run W.** The plan (`data/piece_values/PROTOCOL.md`) was written before any game of the run, and its fingerprint is in the commit message of the run on GitHub. Before the games I tested the analysis only on invented results. With random scores every test came out near zero, and with scores where only pieces on boards that must be moved on were lost, the script found 72 to 75 Elo where 70 was planted. The first of these tests showed that equal weights would let a few central Rooks decide the square test, so I changed the weights in the plan, still before any game. Positions where taking the piece would let the player capture a King at once were left out (11 of 58,216). Protocol errors ended 82 of the 105,348 games (0.08%), below the 1% at which the plan asked for a second count.

**Run Y.** The plan (`data/why/PROTOCOL.md`) was written before any game of the run, and its fingerprint is in the commit messages of the four runs on GitHub. Before I downloaded any game I tested the analysis on invented results. Where I had planted 50 and 100 Elo for M's and W's positions, the script found 42 and 100, it found 30 Elo between the two pools where 30 was planted, and 44 less where the other timeline had to be moved on too, where 40 was planted. In 200 repeats of one cell its 95% intervals held the planted value 94% of the time. All 410,968 planned games were played, and protocol errors ended 275 of them (0.07%), below the 1% at which the plan asked for a second count. Of the three main tests, W's positions cost 21 Elo more than M's on the same night (8 to 33, $p = 0.004$ after Holm's correction), M's positions cost 12 Elo more than in run M (1 to 24, $p = 0.066$), and the two pools differ by 2 Elo (−6 to 10). Both secondary tests pass, the full board ($p < 10^{-10}$) and the other timeline that must be moved on too ($p = 0.028$). The comparison with both rules applied and the checks of what differs between the nights (`data/why/nights/README.md`) were done after the results and are exploratory.

**Run Z.** Run Z tests whether the move between runs M and W and run Y was chance. Its plan (`data/why/PROTOCOL_Z.md`) was written before any game, and its fingerprint is in `NEXT_STEPS.md` and in the commit messages of the eight runs on GitHub. Each replay of run M or W restored that run's own engine source, network, book and number of shards, and the build logs show that the replays of run M used run M's compiled engine and runner byte for byte, and those of run W and Y1 the ones of run W. One thing differs from the plan. The file that tells GitHub how to run the games stayed at its current version, because I couldn't change it from the command line, and with these settings the old and new versions run the same command. Before any game I ran the analysis on stand-ins, halves of runs M and W and Y1's two copies, and it gave back their known gap of 25 Elo. All 776,110 planned games were played, and protocol errors ended 511 of them (0.07%). The main test, the gap in the exact replays minus the gap in Y1's setup, is −1.1 Elo (−10 to 8, $p = 0.8$). The secondary tests find no difference on W's positions (+0.8, $p = 0.76$) or on M's (+1.9, $p = 0.59$), and the repeats of each setup agree as their intervals predict (chi-square 2.95 on 6 degrees of freedom, $p = 0.81$). By the plan this means chance. Against the original runs the exact replays find M's positions 11 Elo dearer and W's 10 cheaper, a gap 21 Elo smaller (−34 to −8).

**Why runs M and W disagreed.** This is the full account behind Section 19.3. Part of the gap came from the rules that chose the positions, and the rest was chance. In run Y I also played M's and W's own positions again, mixed in one book on the same night, each line four times. On these positions run W had found 45 Elo more than run M (30 to 60), and now the gap was 21 (8 to 33). M's positions cost 12 Elo more than the first time and W's 12 less. Together the two runs moved apart by 3.4 standard errors, which happens by chance about once in 1,500 tries, or about once in 120 if I count the dozen comparisons between the two runs among which I noticed this one. So I looked for anything else that differs between the nights. Run W and run Y used the same compiled engine and runner, byte for byte, with the same settings. The engine searched just as deep on both nights, the games were just as long, and it chose the same first move from a line as often across runs as within one, so nothing that the engine keeps from one game to the next changed its play. The machines don't matter either, as the shards of a run differ only by chance. And the two copies of each line in run Y, played on different machines hours apart, agreed with each other within their intervals and differed from runs M and W in the same direction. I found nothing but chance, so I tested it directly. In run Z I played runs M and W again exactly, three times each, with their own compiled programs, books and layout over the machines, and Y1's setup twice more, which is about 780,000 games. If something in the setup of the first runs had moved the cost, the exact replays would show a larger gap than Y1's setup. They show 25 Elo (13 to 36) and Y1's setup 26 (14 to 37), so the difference is −1 Elo (−10 to 8). Every replay of M's positions cost more than run M did and every replay of W's positions less than run W did. Repeats of one setup also agree with each other as closely as their intervals say ($p = 0.81$), so the intervals aren't too narrow. The first runs M and W were unlucky, and the true gap between the two sets of positions on the same night is about 25 Elo. Once I applied both rules to both sets, the gap that I couldn't explain fell from 29 Elo (12 to 47) in the first runs to 10 (−5 to 25) on the same night, which is no longer different from zero. This comparison was exploratory. I also noticed the gap only because it was the largest disagreement between the two runs, and a gap that is picked out that way is usually too large the first time.

**Starting advantage.** This is the check of Section 17.9, made after the results of runs W and Y were known. The untouched game from position $i$ has log-odds $a + \sigma z_i$ and the game without a piece of kind $k$ has $a + \sigma z_i - \delta_k$, where $z_i$ is standard normal and $a$, $\sigma$ and the three $\delta_k$ are fitted for each group of timelines. In the wider version $\delta_k$ also varies normally between positions. Games that weren't won or lost were left out, and the 95% intervals come from 200 resamples of whole positions.

| Mean cost of a Rook, Knight and Bishop | 1 timeline | 2 | 3 or more | Share, 2 | Share, 3 or more |
|:----------------------------|:--:|:--:|:--:|:--:|:--:|
| Average scores (Section 19.3) | 155 | 80 | 44 | 0.51 | 0.28 |
| Own starting advantage | 177 | 121 | 93 | 0.69 (0.65 to 0.74) | 0.53 (0.47 to 0.57) |
| The same, repeated games counted once | 176 | 113 | 85 | 0.64 (0.59 to 0.68) | 0.48 (0.44 to 0.53) |
| The piece's effect varies as well | 210 | 177 | 143 | 0.84 | 0.68 |
| The same, repeated games counted once | 204 | 149 | 112 | 0.73 | 0.55 |

The fitted spread $\sigma$ grows from 0.83 with one timeline to 1.77 and 2.99. Of the two untouched games, 1.9%, 11.2% and 22.4% are the same move for move, and without those pairs the results agree in 58%, 70% and 77% of the positions. An engine that repeats itself makes positions look more decided than they are, which is why the table also counts repeated games once.

**Engine tests.** The plan (`data/engine_tests/PROTOCOL.md`) was written before the counted games, and its fingerprint is in the commit messages of the four runs. The two switches are read from the environment, and when they aren't set the code takes the same path as before. A wrong value stops the engine, so a typing error can't pass silently. On a position with several timelines, a search of depth 1 changed as expected with each switch. Before the plan I played 46 test games on my own computer to test the switches and the scripts, and I saw their scores. None of them count. Of the 16,000 games, 15 were left out because an engine didn't answer in time. In those test games the stronger engine searched to a depth of 8.5 on average and the weaker one to 5.7.

**Normal chess.** The plan for runs N, NS and NM (`data/normal_chess/PROTOCOL.md`) was written before any game that counts, and its fingerprint is in the commit messages on GitHub. A pilot of 2,164 games on my own computer, whose results I looked at, was used only to choose the levels. The analysis is the code of the 5D Chess runs with the starting positions of normal chess. Stockfish 19 refuses positions with more pieces than promotions allow, such as three Bishops next to eight Pawns, so it stopped in every game of NS with a changed piece. I hadn't tested this before. NS was therefore played with Stockfish 18, which has no such rule, and the change was written down and its fingerprint pushed before those games (`data/normal_chess/PROTOCOL_NS18.md`). By then I knew the results of N and NM. N and NM use Stockfish 19. The runs have no engine errors apart from these. With nothing missing, White scores 48% to 52% at every level. A game ends as a draw after 400 half-moves, which happened in 0.1% of the games or fewer.

**Piece values in play.** The plan (`data/engine_tests/PROTOCOL_V.md`) was written before the games, and its fingerprint is in the commit messages of the five runs. The switch for the piece values accepts any list, and with 1, 3, 3, 5 and 9 it gave exactly the same searches as run X's engine on 12 positions. Of the 20,000 games, 13 were left out because an engine didn't answer in time.

# Appendix C. How to repeat this

All of the numbers come from scripts in the project folder, and they run in this order.

1. `scripts/build_phantom_check.sh` builds the small helper that detects check.
2. `scripts/extract_positions.py` replays all games and saves every position.
3. `scripts/describe_positions.py` prints the numbers of Sections 13 and 14, and `scripts/check_archive_unfinished.py` the check of the unfinished games.
4. `scripts/first_regression.py` and `scripts/regression_checks.py` print the numbers of Section 16.
5. `scripts/generate_stage1_figures.py` and `scripts/generate_data_figures.py` draw Figures 3 to 11.
6. `scripts/table13.py` prints Table 13.
7. `scripts/odds_main.py` prints the numbers of Sections 17.2 to 17.7 from the games in `data/odds_main` (Kairos and ftxi), where the plans are as well, its `depths` command checks search depth at level B (Section 20), `scripts/odds_swap_timeouts.py` counts the timeouts of run S2 in other ways, and `scripts/generate_odds_figures.py` draws Figure 12.
8. `scripts/odds_more.py` prints the numbers of runs E, X, K, M and M2 from the games in `data/odds_more`, `scripts/mid_phase_check.py` the check by the stage of the game, and `scripts/generate_dilution_figure.py` draws Figure 13. All of these games were played on GitHub, on the branch `odds` of https://github.com/ilyamiro/5d-chess-engine.
9. `scripts/landmark_check.py` prints Table 19 and the comparison at fixed actions in Section 16.1.
10. `scripts/odds_swap.py` and `scripts/odds_dpawn.py` build the openings of runs S and P and print the numbers of runs S, S2, SF and P, from the games in `data/odds_swap` and `data/odds_dpawn`. `scripts/odds_dpawn2.py` prints the d-Pawn runs of Section 17.6, `scripts/replay5d.py` replays the games piece by piece, `scripts/odds_dpawn_attack_share.py` gives Table 27, and the deep searches and exact mate checks are in `data/odds_dpawn/deep`.
11. `scripts/rules_j7_j8.py` checks the two rules of Sections 2 and 11.1 on the moves that Kairos lists, with the positions in `data/rules_check`, and the scripts in `scripts/rules_outside` compare those moves with 5d-chess-js and 5dcol. `scripts/human_j7_j8.py` checks both rules in the human games of Section 13.1.
12. `scripts/holdout_check.py` chooses the games not used before, replays them and fits Table 14's model on them (Section 16.2), with the games and the output in `data/holdout`.
13. `scripts/engine_tests.py` builds the openings of Section 17.10, prints its results and counts the timelines by replaying the games, from the games in `data/engine_tests`, where the patch for Kairos is as well.
14. `scripts/piece_values.py` builds the positions of run W (with the builder `data/piece_values/odds_where.rs`, also on the branch `odds`) and prints its tests and its secondary and exploratory numbers, from the games in `data/piece_values`. `scripts/piece_value_table.py` collects the values of every method from their reports for Section 19, and `scripts/generate_piece_value_figures.py` draws Figures 14 and 15.
15. `scripts/why_runs.py` builds the books of run Y (with the builder `data/why/odds_why.rs`, also on the branch `odds`), prints its tests with `report` and the exploratory comparison on the same night with `explore`, from the games in `data/why`, and the tests of run Z with `replay`, from the games in `data/why/Z`. `scripts/starting_advantage.py` prints the check of Section 17.9 and the comparison of boards within the same positions (Section 19.4), saved in `data/why/report_starting_advantage.txt`, and has to run before Figure 14 is drawn.
16. `scripts/normal_chess.py` builds the openings and positions of runs N, NS and NM, plays the games with Stockfish and prints the numbers of Section 17.11, from the games in `data/normal_chess`. `scripts/engine_tests.py report` prints Section 17.12 from runs VR, VM, VF, VK and VQ in `data/engine_tests`, and `scripts/level_ratio.py` compares the Rook at levels B and D (Section 17.4).
17. `tests/test_analytics.py` checks the formulas of Sections 4 to 12.
18. `lean/` holds the Lean 4 proofs of the same formulas, and `cd lean && nix-shell -p lean4 --run "lake build"` checks all of them in under a minute.
