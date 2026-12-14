# Advent of Code: Day 4, Perilous Pier

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

Each line of the input is a damaged barcode made of six colors
(`r o y g b v`). Unreadable colors are shown as `?`.

The printer takes a list of instructions (colors) and **repeats that list**
until the barcode is long enough. You pay per instruction, so for each barcode
find the **shortest list** whose repeats match every readable color. A `?` can
be any color. The answer is the total across all barcodes.

## The key idea: try each length, shortest first

If the instruction list has `length` colors, then position `i` of the barcode
is always printed by instruction number `i % length` (the remainder).

For example, with `length = 3`:

```
position:     0 1 2 3 4 5 6 7 8 9
instruction:  0 1 2 0 1 2 0 1 2 0
```

So a length works if **every known color printed by the same instruction is
the same color**. Question marks never cause a problem.

Try `length = 1, 2, 3, ...` and stop at the first one that works. It always
stops by `length = barcode length` at the latest, because copying the barcode
itself always works (any `?` becomes any color you like).

## Worked example: `o??v???y` (needs 5)

| Length | Clash | Works? |
|--------|-------|--------|
| 1 | every position is instruction 0, but `o` ≠ `v` | ✗ |
| 2 | positions 3 and 7 are both instruction 1, but `v` ≠ `y` | ✗ |
| 3 | positions 0 and 3 are both instruction 0, but `o` ≠ `v` | ✗ |
| 4 | positions 3 and 7 are both instruction 3, but `v` ≠ `y` | ✗ |
| 5 | positions 0 and 5: `o` and `?`; 2 and 7: `?` and `y`; no clashes | ✓ |

The full example list needs 3 + 2 + 5 + 4 + 1 + 1 = **16** instructions.

## How the solution works

`solution.dart` has three functions:

- **`solve(lines)`** skips blank lines, checks each barcode contains only
  `roygbv?`, and adds up `shortestPattern` for each one.
- **`shortestPattern(barcode)`** tries each length from 1 upwards and returns
  the first one `fits` accepts.
- **`fits(barcode, length)`** keeps one slot per instruction. For each known
  color it works out its slot (`i % length`). The first color seen fills the
  slot; any later color in that slot that's different means this length fails.

**Speed:** a barcode of length n takes at most n tries of n steps each, so
about n² steps. That's instant for barcodes a few thousand colors long.

## Checking against the examples

`check_examples.dart` checks each of the 6 example barcodes on its own, then
checks that the whole list adds up to 16:

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The example list from the puzzle (prints 16)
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
| `check_examples.dart` | Checks all 6 example barcodes and the total of 16 |
| `example.txt` | The example list from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
