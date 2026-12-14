# Advent of Code: Day 8, Word Pass

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

Start with a short **seed** string. On step N (N = 1, 2, 3, …), take the N
letters starting at the Nth letter, reverse them, and add them to the end:

```
seed     abcde
step 1   abcde + a          (letter 1, reversed)
step 2   abcdea + cb        (letters 2-3 "bc", reversed)
step 3   abcdeacb + edc     (letters 3-5 "cde", reversed)
...
```

The password is `length` letters long, starting at letter number `start`.
For the example (seed `abcde`, start 60, length 8) it's **`dceacbed`**.

## The key idea: don't build the string, trace each letter back

The example only needs about 70 letters, so you could just build the string.
But the real input may ask for a letter billions (or far more) positions in,
which wouldn't fit in memory. So the solution never builds the string.

**Every letter past the seed is a copy of an earlier letter.** If you can work
out *which* earlier letter, you can keep stepping back until you land inside
the seed, then just read it.

**Which step added a position?** After step n the string has grown by
1 + 2 + … + n = n(n + 1)/2 letters (a "triangle number"). So for a position
p letters past the end of the seed, the step that added it is the first n
where n(n + 1)/2 > p. That's roughly √(2p), adjusted by one or two.

**Where was it copied from?** Step n copied letters n to 2n − 1 (counting
from 1) and wrote them backwards. So the k-th letter it added (counting from
0) came from position 2n − 2 − k (counting from 0).

**Worked example:** the password's first letter is letter 60, so position 59
counting from 0.

| Position | Past the seed | Step that added it | Copied from |
|----------|---------------|--------------------|-------------|
| 59 | 54 | 10 (steps 1-9 added 45 letters, so step 10 added 45-54) | 2·10 − 2 − (54 − 45) = **9** |
| 9 | 4 | 3 (steps 1-2 added 3 letters, so step 3 added 3-5) | 2·3 − 2 − (4 − 3) = **3** |
| 3 | inside the seed | | `abcde`[3] = **d** |

Each jump goes from about p back to about √(8p), so even a position like
10⁴⁰ reaches the seed in only a handful of jumps.

## How the solution works

- **`parse`** pulls the seed, start and length out of the input with regular
  expressions. The numbers are `BigInt`s (no size limit), in case the real
  input's start is too big for a normal `int`.
- **`solve`** asks `letterAt` for each password position in turn and joins the
  letters. The puzzle counts from 1, so it subtracts 1 first.
- **`letterAt`** keeps calling `copiedFrom` until the position is inside the
  seed, then reads the letter.
- **`copiedFrom`** does one jump back: it estimates the step with a square
  root, nudges it up or down until it's exact, then applies 2n − 2 − k.
  It also checks the step's letters actually existed. With a one-letter seed,
  step 2 would need letters that aren't there yet, so it stops with an error.
- **`triangle(n)`** is n(n + 1)/2.
- **`squareRoot`** is a whole-number square root for `BigInt`, which Dart
  doesn't provide. It uses Newton's method: start with a guess that's too
  big, then keep averaging it with value ÷ guess until it stops shrinking.

## Checking against the examples

`check_examples.dart` checks:

- the strings the puzzle shows after steps 1, 2, 3, 4 and 11, rebuilt letter
  by letter with the fast method,
- the example password `dceacbed`,
- the fast method against a slow version that really builds the string, for
  the first 50,000 letters of five random seeds (lengths 2 to 26),
- `squareRoot` on exact squares and the numbers either side,
- that a 1,000-letter password starting at letter 10⁴⁰ comes back in under a
  second,
- that a one-letter seed is rejected with an error.

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# The example from the puzzle (prints dceacbed)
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
| `check_examples.dart` | Checks the example and compares against a slow version |
| `example.txt` | The example input from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
