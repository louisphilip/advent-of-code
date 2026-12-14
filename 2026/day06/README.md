# Advent of Code: Day 6, Obscured Airfield

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

The lights form a square grid, and each light is wired to the lights directly
above, below, left and right of it. The input lists the wires but **not where
each light sits**. Find the ID of the light in the exact middle.

```
Input           The grid it describes
7-8             4--9--2
6-9,8           |  |  |
1-4,6           1--6--5      the middle light is 6
5-7,6,2         |  |  |
9-2,4           3--8--7
3-1
8-3
```

`5-7,6,2` means light 5 is wired to 7, 6 and 2. Wires work both ways.

## The key idea: corners are easy, and the middle is equally far from all four

1. **Corners are the only lights with exactly 2 neighbours** (edges have 3,
   inside lights have 4). So the four corners can be found straight away.
2. **Distance** here means the fewest wires you walk along to get from one
   light to another. In a grid n lights wide, the middle light is exactly
   n − 1 wires from every corner. In the example (n = 3), 6 is 2 wires from
   each of 4, 2, 3 and 7.
3. **No other light does that.** A light at row r, column c is r + c wires
   from the top-left corner and r + (n − 1 − c) from the top-right. Both
   equal n − 1 only when c is the middle column. The bottom corners force r
   to be the middle row in the same way.

So: find the 4 corners, measure every light's distance from each one, and
pick the light that's n − 1 from all four.

## How the solution works

`solution.dart` has four functions:

- **`parse(lines)`** builds a map from each light to the **set** of lights
  it's wired to. Every wire is added from **both** ends, so `1-4` also tells
  light 4 about light 1. That's also how lights with no line of their own
  (like 4) get into the map. Using sets means a wire listed twice is only
  stored once.
- **`distancesFrom(wires, start)`** is a **breadth-first search**. It starts
  at one light (distance 0), then visits its neighbours (distance 1), their
  neighbours (distance 2), and so on, using a queue so nearer lights are
  always handled first. That guarantees each distance is the shortest one.
- **`findMiddle(wires)`**:
  1. Works out the width n as √(number of lights). It stops with an error if
     that isn't a whole number, or if it's even (an even grid has no single
     middle).
  2. Finds the corners (exactly 2 neighbours) and checks there are 4.
  3. Runs `distancesFrom` from each corner.
  4. Keeps the lights that are n − 1 from all four corners, and checks there's
     exactly one.
- **`solve(lines)`** is just `findMiddle(parse(lines))`.

**Speed:** four BFS runs touch each light and wire a few times, so the work
grows in step with the grid size. On a 1001 × 1001 grid (a million lights)
it takes about 1.5 seconds. Running a BFS from every light instead would
take millions of times longer.

## Checking against the examples

`check_examples.dart` checks:

- `parse()` on the example: 9 lights, light 4 knows about light 1, and light
  6's neighbours are 1, 5, 8 and 9,
- that the example's middle light is **6**,
- shuffled 5×5, 7×7, 11×11 and 51×51 grids with random IDs and lines in a
  random order (generated from a fixed seed, so every run is the same),
- that a grid with an even width is rejected with an error.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The example manual from the puzzle (prints 6)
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
| `check_examples.dart` | Checks the example plus larger shuffled grids |
| `example.txt` | The example manual from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
