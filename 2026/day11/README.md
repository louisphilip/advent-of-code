# Advent of Code: Day 11, Sprawling Warehouse

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

The input is a program for a tiny computer with one storage slot, the
**accumulator** (`acc`). There are only two instructions:

| Instruction | What it does | Example |
|-------------|--------------|---------|
| `acc = acc + X` | add X | 11 → `acc = acc + -3` → 8 |
| `acc = X - acc` | subtract acc **from** X | 8 → `acc = 93 - acc` → 85 |

Either can end with a condition, `if acc < Y` or `if acc > Y`, and is skipped
if the condition is false. Start `acc` at **2026**, run every line once from
top to bottom, and the final `acc` is the answer. The example gives **3545**.

## The key idea: just run it, carefully

There are no loops or jumps, so this is a straight simulation. The care is
in the details:

- **`X - acc` is not `acc - X`.** It flips the sign and shifts: 93 − 8 = 85.
- **The condition uses the value *before* the instruction runs.**
- **Equal doesn't count.** `if acc > 5` is false when acc is exactly 5.
- **Numbers can be large.** The real input has values in the tens of
  trillions, so the accumulator is a `BigInt` (no size limit) to rule out
  overflow.

Tracing the example from 2026:

| Instruction | Runs? | acc |
|-------------|-------|-----|
| `acc + 48 if acc < 460` | no | 2026 |
| `1538 - acc` | yes | −488 |
| `2109 - acc if acc > 1055` | no | −488 |
| `acc + 513` | yes | 25 |
| `acc + -8 if acc > 1554` | no | 25 |
| `3937 - acc` | yes | 3912 |
| `4773 - acc if acc > 2385` | yes | 861 |
| `acc + 1 if acc > 2380` | no | 861 |
| `4765 - acc if acc < 2382` | yes | 3904 |
| `acc + -1 if acc < 2384` | no | 3904 |
| `4769 - acc if acc < 2385` | no | 3904 |
| `acc + -359` | yes | **3545** |

## How the solution works

- **`instructionPattern`** is one regular expression that matches both
  instruction forms, with or without a condition. Its groups capture X (in
  group 1 for `acc + X`, group 2 for `X - acc`), the comparison sign, and Y.
- **`run(lines, start)`** goes through the lines in order. For each one it
  checks the condition (if any) against the current `acc` and skips the line
  if it's false. Otherwise it applies the instruction. A line that matches
  neither form stops the program with an error instead of being skipped.
- **`solve`** runs the program starting from 2026.

**Speed:** one pass over the lines, so it's instant.

## Checking against the examples

`check_examples.dart` checks:

- the four small examples from the rules (11 → 8, 8 → 85, 90 → 100, and
  running the conditional a second time doing nothing),
- both conditions with the accumulator equal to the limit, and on the other
  side of it,
- a negative limit,
- the full example program on 2026 (**3545**),
- numbers bigger than a normal `int` can hold,
- that an unknown instruction is rejected with an error.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The example program from the puzzle (prints 3545)
dart run solution.dart example.txt

# Solve your own puzzle input (save it as input.txt first)
dart run solution.dart
```

## Files

| File | What it is |
|------|------------|
| `solution.dart` | The solution, with a comment on every line |
| `GUIDE.md` | Questions and hints for solving it yourself (no spoilers) |
| `check_examples.dart` | Checks every example from the puzzle and the edge cases |
| `example.txt` | The example program from the puzzle text |
| `input.txt` | Your personal puzzle input |
