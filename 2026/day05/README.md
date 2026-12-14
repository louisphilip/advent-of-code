# Advent of Code: Day 5, Rhythmic Factory

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

A "fancy microwave" screen starts at `0`. The puzzle input is its list of
buttons. Find **every distinct number** the screen can show after **at most
three** presses, and add them up.

| Button | What it does | Example |
|--------|--------------|---------|
| `[A]` | Append A's digits (a screen showing 0 becomes A) | 3 → `[3]` → 33 |
| `[*A]` | Multiply by A | 123 → `[*11]` → 1353 |
| `[/A]` | Divide by A, rounding down | 118 → `[/7]` → 16 |
| `[A->B]` | Replace every A in the digits with B | 101 → `[1->8]` → 808 |
| `[oct]` | Write the number in base 8, read it back as decimal | 123 → `[oct]` → 173 |
| `[bksp]` | Delete the last digit (one digit becomes 0) | 26 → `[bksp]` → 2 |

## The key idea: try everything, round by round

Three presses is a small number, so we can simply try every possibility:

```
round 0:  {0}
round 1:  press every button on every number from round 0
round 2:  press every button on every number from round 1
round 3:  press every button on every number from round 2
answer:   add up every distinct number from all four rounds
```

Storing each round in a **set** means a number reached in several ways is
only kept once, both for the next round and for the final sum. This is a
breadth-first search, limited to three steps.

**How much work:** with B buttons there are at most B + B² + B³ presses to
try. Even 20 buttons is only about 8,400, so it's instant.

## How the solution works

`solution.dart` turns each button into a small function that takes the
screen's number and returns the new one (the `Button` type):

- **`parseButtons`** finds every `[...]` label in the input with a regular
  expression, so it doesn't matter whether buttons are on one line or many.
- **`parseButton`** looks at one label and builds the matching function.
  Some buttons are easier to do as text, others as arithmetic:
  - `[A]` appends text: `"$n$A"`. Reading `"0" + A` as a number gives A, so
    the "replace 0 with A" rule comes for free.
  - `[A->B]` swaps text with `replaceAll`. Leading zeros it creates (like
    `101` with `[1->0]` → `000`) disappear when the text is read back as a
    number.
  - `[oct]` uses `toRadixString(8)` to get the base-8 digits.
  - `[bksp]` is just dividing by 10 and rounding down: 26 → 2, 2 → 0, 0 → 0.
  - Unknown labels and `[/0]` stop with an error instead of guessing.
- **`reachable`** runs the round-by-round search above.
- **`solve`** adds up everything `reachable` returns.

Numbers use Dart's `BigInt`, which has no size limit. Three appends or
multiplications can quickly produce numbers too big for a normal `int`, and
`BigInt` means that can't silently go wrong.

## Checking against the examples

`check_examples.dart` checks:

- all 13 single-button examples from the puzzle text (the table above, and
  more),
- that the example microwave reaches exactly the 22 numbers the puzzle lists,
- that they add up to **4268**.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The example buttons from the puzzle (prints 4268)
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
| `check_examples.dart` | Checks every button example, the list of reachable numbers and the sum |
| `example.txt` | The example buttons from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
