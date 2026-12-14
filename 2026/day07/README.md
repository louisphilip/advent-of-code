# Advent of Code: Day 7, Lava Flows

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

Each line says where one named location is, in one of three ways:

| Instruction | Meaning |
|-------------|---------|
| `X is at 123,456` | X is at that exact position |
| `Y is -2,+8 from X` | start at X and move −2 across, +8 down |
| `Z is between X and Y` | Z is exactly halfway between X and Y |

The lines are in no useful order, and many are decoys that have nothing to do
with the shovel. Find where `SHOVEL` is.

**A catch the example doesn't show:** in the real input, some locations are
described **more than once**, and some of those descriptions lead nowhere:

```
TNFH is -141,-148 from PHM      PHM is never defined: a dead end
TNFH is -141,-148 from SFKNF    SFKNF is defined: this one works
```

"Each named by a unique sequence of capital letters" means two locations
never share a name. It doesn't mean each name has only one instruction.

## The key idea: work forwards from what's known

Each instruction depends on zero, one or two other locations. In the example:

```
SHOVEL = between F and C
         F = at 9960,13817                       known
         C = -91,+60 from D
             D = between E and B
                 E = at 10379,13888              known
                 B = +17,-161 from A
                     A = at 10606,13707          known
```

Start with the fixed positions (A, E, F). Then keep running any instruction
whose inputs are all known: B, then D, then C, then
**SHOVEL = 10185,13797**.

Working forwards handles the catch for free. A location is found as soon as
**any** of its instructions can run. Dead ends (like the route via `PHM`) and
instructions that go round in a circle are simply never able to run, so they
can't send the program down a wrong path or loop forever.

## How the solution works

**Reading the instructions.** `Locations.parse` matches each line against
three regular expressions, one per instruction shape, and stores it as a
**rule**: `AtRule`, `OffsetRule` or `BetweenRule`. Each rule knows:

- `needs`: which other locations it depends on (none, one or two),
- `locate`: how to work out its position once those are known.

It stops with an error on a line that doesn't fit any shape.

**Working forwards.** `_workOutEverything` does this once:

1. For each instruction, count how many of the locations it needs are still
   unknown, and add it to a waiting list for each of them.
2. Instructions that need nothing (`is at`) are **ready** straight away.
3. Take a ready instruction and work out its position. If that location is
   new, remember it and tell everything on its waiting list: each one has one
   fewer unknown input, and any that reach zero become ready.
4. Repeat until nothing is ready.

Every instruction runs at most once, so it's fast, and there's no function
calling itself, so long chains can't crash it (a "stack overflow"). The
checks run a 200,000-step chain.

**Checking for contradictions.** If a second instruction for an
already-known location runs, the two positions must match. If they don't,
the program stops with an error instead of picking one. In the real input,
every location that's described more than one workable way agrees.

If `SHOVEL` is never found, because every route to it is a dead end or a
circle, the program stops and says so.

**Exact halves.** "Exactly halfway" between 0 and 1 is 0.5, and halfway
between halves gives quarters. Rounding could quietly give the wrong answer,
so positions use a small `Dyadic` class: a fraction whose bottom is a power
of 2 (like 5/2 or 3/4), stored with `BigInt` so it never overflows. Halves
that later combine back into whole numbers (halfway between 0.5 and 1.5 is 1)
print as whole numbers. The example's answer is whole, so it prints
`10185,13797`. If your answer isn't, it prints exactly, e.g. `10185.5,13797`.

**Speed:** each instruction runs at most once, so the real input (about 800
lines) takes a fraction of a second.

## Checking against the examples

`check_examples.dart` checks:

- each step of the puzzle's walkthrough (B, D, C, SHOVEL),
- the two small examples from the rules (121,464 and 122,460),
- exact halves, halves that become whole again, and negative halves,
- that a location described twice uses the route that works, whichever order
  the lines are in,
- that two descriptions that agree are fine, and two that disagree are
  rejected with an error,
- that a location only reachable through an undefined name, or through a
  circle, is reported as impossible,
- a 200,000-step chain, to make sure long chains don't crash it.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The example instructions from the puzzle (prints 10185,13797)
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
| `check_examples.dart` | Checks the walkthrough, the rule examples and the tricky cases |
| `example.txt` | The example instructions from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
