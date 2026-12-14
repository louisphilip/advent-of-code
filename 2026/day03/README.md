# Advent of Code: Day 3, Foggy Forest

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

The input is a map of trees (`#`) and ground (`.`). Count every **grid-aligned
square** (sides running straight across and straight down, not tilted) that
has a tree on all four corners. Squares can be any size and can overlap.

```
#.#.#
.....      This map has 5 squares:
#.#.#      four of side 2, and one of side 4
.....      that uses the four outer corners.
#.#.#
```

## The key idea: two trees in a row decide the whole square

Pick any two trees in the same row. They must be the top-left and top-right
corners, so the distance between them is the side length. That tells you
exactly where the bottom corners have to be:

```
(row, left) ---- side ---- (row, right)
     |                          |
   side                       side
     |                          |
(row + side, left) ------ (row + side, right)
```

So for every pair of trees in a row, check the two cells `side` rows below.
If both are trees, that's one square.

Each square has exactly one top edge, so this counts every square exactly once.

## How the solution works

`solution.dart`:

1. Drops blank lines and checks every row contains only `#` and `.`.
2. For each row, lists the columns that hold a tree, e.g. `#.#.#` → `[0, 2, 4]`.
3. For every pair of those columns, works out `side` and checks the two
   bottom corners with `isTree`. `isTree` returns false for anything off the
   edge of the map, so the code never reads past the map's edge.
4. Returns the total.

**Speed:** with R rows and at most k trees per row, this does about R × k²/2
checks. Even a dense 1000 × 1000 map is about 500 million cheap checks,
which takes a few seconds in Dart. A typical puzzle input is much smaller.

## Checking against the examples

`check_examples.dart` runs `solve()` on all 10 example maps from the puzzle
and compares each result with the expected answer:

```sh
dart run check_examples.dart   # prints PASS for each, then "All 10 examples pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The 5-square example (prints 5)
dart run solution.dart example.txt

# Solve your own puzzle input (save it as input.txt first)
dart run solution.dart
```

Your puzzle input is tied to your Advent of Code account. Download it from the
puzzle page while logged in and save it as `input.txt` in this folder.

## Files

| File | What it is |
|------|------------|
| `solution.dart` | The solution, with a comment on every line |
| `GUIDE.md` | Questions and hints for solving it yourself (no spoilers) |
| `check_examples.dart` | Runs all 10 examples from the puzzle and reports PASS/FAIL |
| `example.txt` | The 5-square example map |
| `input.txt` | Your personal puzzle input (you add this) |
