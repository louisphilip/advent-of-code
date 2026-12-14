# Day 11 guide: Sprawling Warehouse

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

The input is a program with two instructions, `acc = acc + X` and
`acc = X - acc`, each optionally followed by `if acc < Y` or `if acc > Y`.
Start the accumulator at 2026, run every line once from top to bottom, and
report the final value.

## Things to think about

**Reading the instructions**

- How many different shapes of line are there? Could one regular expression
  match all of them, with optional parts?
- Numbers can be negative (`acc + -8`). Does your pattern allow a minus sign?

**Running them**

- `acc = X - acc` is easy to get backwards. What does it give when acc is 8
  and X is 93?
- The condition is checked against which value: the one before the
  instruction, or after?
- `if acc > 5` when acc is exactly 5: run or skip?

**Things that could go wrong**

- Look at the size of the numbers in your input. Could adding them up go
  past the largest normal Dart `int`?
- What should happen with a line that doesn't match any shape?

**Checking yourself**

- Trace the example by hand: it starts at 2026 and should end at 3545. Write
  down acc after each line and compare with your program's.

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: one pattern for every line</summary>

`^acc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?$`
captures X in group 1 or 2 (depending on the form), and the comparison and Y
in groups 3 and 4 when there's a condition.

</details>

<details>
<summary>Hint 2: the loop</summary>

For each line: if there's a condition and it's false for the current acc,
skip the line. Otherwise apply it: `acc + X` or `X - acc`. Use `BigInt` so
large numbers stay exact.

</details>
