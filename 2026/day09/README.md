# Advent of Code: Day 9, Peaceful Parlor

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

The input is a grid sketch of a circuit board:

| Tile | Meaning | Connects | Base time |
|------|---------|----------|-----------|
| `#` | obstruction | nothing | — |
| `.` | damaged trace, shape unknown | ? | — |
| `\|` | vertical | above, below | 2 |
| `-` | horizontal | left, right | 3 |
| `F` | corner | below, right | 5 |
| `7` | corner | below, left | 7 |
| `L` | corner | above, right | 11 |
| `J` | corner | above, left | 13 |

Every `.` is really a trace, and every trace connects in exactly two
directions. Work out as many `.` shapes as you can, then add up the print time
of every known trace: base time × (1 + row + 1000 × column), counting rows and
columns from 0.

## The key idea: rule shapes out until nothing changes

Two neighbouring tiles either **both** connect to each other, or **neither**
does. The edge of the board and obstructions never connect.

So give every `.` tile a list of the six shapes it *could* be, and keep
crossing shapes off:

- A shape that connects **towards** a neighbour is only possible if that
  neighbour could connect back.
- A shape that **doesn't** connect towards a neighbour is only possible if
  that neighbour could also not connect.

Whenever a tile loses a shape, its neighbours might now be able to cross
something off too, so re-check them. When nothing more can be crossed off, a
tile with exactly one shape left has been deduced.

In the first example, the top-left `.` can't connect up or left (edge of the
board), so of the six shapes only `F` survives. The `.` left of the top `#`
can't connect up or right, so only `7` survives. The tile between them now
has neighbours on both sides that connect to it, so it must be `-`. And so on.

The totals for all three examples match the puzzle exactly. That confirms
this kind of neighbour-by-neighbour reasoning is what the puzzle means by
"deduce".

## How the solution works

**Shapes as bits.** Each direction is one bit (up = 1, right = 2, down = 4,
left = 8), and a shape is the two bits it connects (`F` = down + right).
"The shapes a tile could still be" is also a number, with one bit per shape:
all six bits for `.`, one bit for a known trace, none for `#`. Crossing a
shape off is just clearing its bit.

- **`parse`** turns the sketch into that grid of possibilities, and stops with
  an error if rows are different widths or a character isn't recognised.
- **`deduce`** keeps a **to-do list** of tiles, starting with all of them.
  For each tile it looks in all four directions and keeps only the shapes the
  neighbour allows (off the board counts as an obstruction). If something was
  crossed off, the tile's neighbours go back on the list. If **everything** is
  crossed off, the sketch contradicts itself, so it stops with an error.
- **`printTime`** adds base time × (1 + row + 1000 × column) for every tile
  with exactly one shape left. Obstructions and undecided tiles add nothing.
- **`draw`** prints the grid the way the puzzle does, which the checks use to
  compare with the puzzle's pictures.

**Speed:** a tile is only re-checked when a neighbour changes, and each tile
can only lose shapes six times, so the work grows in step with the board's
size. A 500 × 500 board takes about half a second.

## Checking against the examples

`check_examples.dart` checks:

- the puzzle's first three deductions (`F-7` at the top left),
- the fully deduced grid and total for the first example (**290521**),
- the tiny undamaged board (**50104**),
- the fully deduced grid and total for the larger example (**1853455**),
- the position factor example (a `J` 26 rows down, 3 columns across: **26338**),
- that a sketch that contradicts itself, and one with ragged rows, are each
  rejected with an error.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The first example from the puzzle (prints 290521)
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
| `check_examples.dart` | Checks all three examples, grids and totals |
| `example.txt` | The first example sketch from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
