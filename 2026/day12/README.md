# Advent of Code: Day 12, Unfathomable Workshop

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

Each room in the input has two forms:

- **Recursive mode:** a square grid of room names.
- **Mundane mode:** a square maze of walls (`#`) and floor (`.`) with one
  opening in the middle of each side.

The workshop is room `T` in recursive mode. Each **expansion** replaces every
name with that room's recursive grid. After **eight** expansions, every name
is deployed in mundane mode. Find the fewest steps from any floor cell in the
leftmost column to any floor cell in the rightmost column.

With 19 × 19 rooms, that map is 19¹⁰ ≈ **6.1 trillion cells wide**, about
37 million million million cells in total. It can't be built.

## The key idea: every room is a pipe, at every size

**Each mundane room is like a pipe tile.** Its four doors connect in one of
12 patterns: nothing, a straight or corner pipe, a T-junction, or a cross.
For example, `T` connects left to right in 30 steps, and nothing else.

**The input is self-similar.** In every room's recursive grid:

- the only edge doors that lead to any other edge door are the four in the
  middle, and
- those middle doors connect in exactly the same pattern as the room's own
  maze.

So a big block built from room X (X's recursive grid, expanded any number of
times) **also** behaves like a single pipe tile with four doors, just with
longer distances. Every other door on its edge only leads into dead ends.

**That means each room needs only 4 × 4 numbers per level:** the distances
between its doors. Level 0 is the mundane maze. Each level up is a 19 × 19
grid of level-below rooms, and its door-to-door distances come from a
shortest-path search over that grid. The workshop is `T` at level 9, and the
answer is its left-to-right distance.

## How the solution works

- **`parse`** splits the input at each `Room "X":` header, and each room at
  blank lines into its two grids.
- **`validate`** checks every room is the same odd size, every name used is
  defined, and every mundane room has exactly one opening per side, in the
  middle. Anything else stops with an error.
- **`mundaneDistances`** (level 0) runs a breadth-first search from each door
  of each mundane maze.
- **`nextLevel`** builds the next level up. For each room and each door it
  calls **`shortestFrom`**, which runs **Dijkstra's algorithm** over points
  (child, door):
  - walking across a child from one door to another costs that child's
    distance from the level below,
  - stepping out of a door into the facing door of the neighbouring child
    costs 1 step.

  A `SplayTreeSet` (a sorted set from `dart:collection`) is used as the
  priority queue, so no extra packages are needed.
- **`checkOnlyMiddleDoorsMatter`** checks the self-similar property at
  **every** level, using that level's distances. If it ever failed, the
  shortcut wouldn't be valid, so the program would stop with an error rather
  than give a wrong answer.
- **`solve`** goes up from level 0 to level 9 (T's grid plus eight
  expansions) and returns T's left-to-right distance.

**Speed:** 9 levels × 36 rooms × 4 searches over 1,444 points each, which
takes well under a second. The answer is about 10¹⁵, far below where Dart's
`int` could overflow (about 9.2 × 10¹⁸); the checks confirm the largest
distance at any level stays well clear.

## Checking it

The puzzle's example grids aren't saved in this folder (they were described,
not pasted), so the checks use the real input. `check_examples.dart`:

- **builds the real map** for no expansions (361 × 361) and one expansion
  (6,859 × 6,859, 47 million cells), searches it the slow, certain way from
  every left-edge floor cell, and compares with the level-by-level answer
  (**1286** and **39102**, both match),
- checks the largest distance after eight expansions is far from overflow.

Two expansions would be 17 billion cells, too big to build, which is why the
shortcut is needed.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# Solve your puzzle input (saved as input.txt)
dart run solution.dart
```

## Files

| File | What it is |
|------|------------|
| `solution.dart` | The solution, with a comment on every line |
| `GUIDE.md` | Questions and hints for solving it yourself (no spoilers) |
| `check_examples.dart` | Compares against a brute-force search of the real map at small sizes |
| `input.txt` | Your personal puzzle input |
