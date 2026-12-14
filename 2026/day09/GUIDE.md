# Day 9 guide: Peaceful Parlor

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

The input is a grid of obstructions (`#`), known traces (`| - F 7 L J`) and
damaged traces (`.`). Every damaged tile is really a trace that connects in
exactly two directions. Deduce as many damaged shapes as you can, then add up
the print times of every known trace.

## Things to think about

**What the rules really say**

- If tile A connects to its right, what must be true of the tile to A's
  right? And if A does **not** connect to its right?
- How should the edge of the board behave? An obstruction?
- Walk through the puzzle's first three deductions (`F`, then `7`, then `-`).
  What fact about the neighbours made each one certain?

**Representing "not sure yet"**

- A damaged tile could be any of six shapes. How will you store "could be
  F, 7 or -" so you can cross shapes off one at a time?
- What's the simplest way to ask "does this shape connect upward?" Could you
  give each direction a number?

**Deducing**

- After you rule something out in one tile, which other tiles might now be
  able to rule something out?
- When do you stop?
- Do you need to try whole solutions (guess and backtrack), or is crossing
  shapes off neighbour by neighbour enough? Check your total against the
  puzzle's examples to find out what level of deduction it expects.

**Scoring**

- Which tiles count: known traces, deduced traces, undecided tiles,
  obstructions?
- The position factor is 1 + rows from the top + 1000 × columns from the
  left. Check it: a `J` in the bottom-right of a 26-tall, 3-wide board is
  13 × 2026 = 26338.

**Things that could go wrong**

- What should happen if every shape gets ruled out for some tile?
- Are all rows the same width?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: directions and shapes as bits</summary>

Give each direction a bit (up = 1, right = 2, down = 4, left = 8). A shape is
the two bits it connects, so `F` = down + right = 6. "Does it connect
upward?" is just `shape & 1 != 0`.

</details>

<details>
<summary>Hint 2: possibilities as bits too</summary>

For each tile, store which of the six shapes are still possible as a 6-bit
number: all bits set for `.`, one bit for a known trace, none for `#`.

</details>

<details>
<summary>Hint 3: the deduction loop</summary>

Keep a to-do list of tiles. For a tile, look at each neighbour: keep a shape
that connects towards it only if the neighbour could connect back, and keep a
shape that doesn't only if the neighbour could also not connect. Treat the
board's edge and `#` as "never connects". If the tile lost any shapes, add
its neighbours to the list. Stop when the list is empty.

</details>
