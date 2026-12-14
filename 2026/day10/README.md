# Advent of Code: Day 10, Icy Expanse

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

The input is several maps ("regions") separated by blank lines. Each has
paths (`.`), crystals (`#`), robots (`@`) and shelters (`S`). One instruction
moves one robot one step up, down, left or right. Robots can't step on
crystals or on each other.

For each region, find the fewest instructions to get every robot into its own
shelter. The answer is those numbers multiplied together. In the example,
28 × 36 × 48 = **48384**.

## The key idea: blocking never costs extra, so it's a pairing problem

**Without blocking,** each robot would walk the shortest route to a shelter,
and we'd just need to decide **which robot goes to which shelter** so the
total walking distance is as small as possible.

**Does blocking change that?** No. Robots are interchangeable: it doesn't
matter which robot ends up in which shelter. So if robot A's route runs into
robot B, they can **swap jobs**: B carries on along A's route to A's
shelter, and A heads for B's shelter instead. A was one step from B, so A's
new trip is at most one step longer than B's old one, which exactly matches
the step A no longer has to take. The total never goes up, and progress
always continues, so the best pairing's total can always be achieved.

That's an argument, not a guarantee the code is right, so `check_examples.dart`
also compares against a **brute-force search** that tries every possible
sequence of moves with robots really blocking each other. They agree on
every map tried (300 random maps in the checks, plus a separate run of 1,910
narrow-corridor maps with up to 4 robots).

**So for each region:**

1. Measure the walking distance from every robot to every shelter.
2. Find the pairing (each robot gets a different shelter) with the smallest
   total. This is the classic **assignment problem**.

## How the solution works

- **`splitRegions`** splits the input at blank lines.
- **`fewestInstructions`** finds the robots and shelters, checks there are
  enough shelters, measures distances, and finds the cheapest pairing.
- **`walkingDistances`** is a **breadth-first search** from one robot: it
  finds the fewest steps to every tile it can reach, avoiding crystals.
- **`cheapestPairing`** solves the assignment problem with the **Hungarian
  algorithm**. Trying every pairing would explode (10 robots already have
  3.6 million orders); this takes about robots² × shelters steps.
  - The idea: give every robot and shelter a "price". After subtracting
    prices, some pairs cost exactly 0. Robots are added one at a time, always
    pairing along 0-cost links. When stuck, prices shift by the smallest
    amount that creates a new 0-cost link.
  - If the best pairing still needs a robot to reach a shelter it can't get
    to, it stops with an error.
- **`solve`** multiplies the regions' answers together as a `BigInt`, so a
  big product can't overflow.

It also works when a region has **more shelters than robots**: each robot
still gets its own shelter, and the spare ones stay empty.

## Checking against the examples

`check_examples.dart` checks:

- the puzzle's first region (**28**), with both the fast method and brute
  force,
- splitting and multiplying (three copies of that region give 28³ = 21952),
- four hand-made corridors where robots get in each other's way, against
  brute force,
- 300 random small maps against brute force,
- that too few shelters, and a walled-off robot, are each rejected with an
  error.

The puzzle's second and third example regions (36 and 48) aren't included
yet: the screenshot was too small to copy their walls exactly. Paste them as
text to add them.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The first example region (prints 28)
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
| `check_examples.dart` | Checks the example, corridors and random maps against brute force |
| `example.txt` | The first example region from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
