# Day 3 guide: Foggy Forest

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

The input is a map of trees (`#`) and ground (`.`). Count every grid-aligned
square that has a tree on all four corners. Squares can be any size and can
overlap.

## Things to think about

**What counts as a square?**

- "Grid-aligned" means sides run straight across and straight down. How does
  the all-trees 5 × 5 example (30 squares) confirm that? Count the 1 × 1,
  2 × 2, 3 × 3 and 4 × 4 squares.
- Does a square need trees along its sides, or only at the corners?

**How many things decide a square?**

- A square has four corners. How many of them do you need to **choose**
  before the others are fixed? Could you pick two corners and work out where
  the other two must be?
- Which two corners make that easiest?

**Not counting twice**

- If you find squares starting from different corners, could the same square
  be found more than once? How can you make sure each square is found
  exactly once?

**Things that could go wrong**

- A square near the bottom or right edge might need a corner that's off the
  map. How will you avoid reading outside the grid?
- Could the rows be different lengths?

**Speed**

- How many checks does your idea need for a map with R rows and C columns?
  Can you skip the ground cells?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: two corners are enough</summary>

Pick two trees **in the same row** and treat them as the top-left and
top-right corners. The gap between them is the side length.

</details>

<details>
<summary>Hint 2: where the other corners are</summary>

If the top corners are at `(row, left)` and `(row, right)` with
`side = right - left`, the bottom corners must be at `(row + side, left)` and
`(row + side, right)`. Check those two cells.

</details>

<details>
<summary>Hint 3: counting each square once</summary>

Every square has exactly one top edge, so trying every pair of trees in every
row finds each square exactly once. A small `isTree(row, col)` helper that
returns false for anything off the map keeps the edges safe.

</details>
