# Advent of Code: Day 1, Dusty Shed

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

The input is a list of container IDs, one per line. Find the **three IDs that
appear most often** and multiply them together.

The example input (`example.txt`) contains:

| ID | Times it appears |
|----|------------------|
| 57 | 6 |
| 43 | 5 |
| 76 | 4 |
| 78 | 3 |
| 45 | 2 |
| 55 | 1 |

The top three are 57, 43 and 76, so the answer is 57 × 43 × 76 = **186276**.

## How the solution works

`solution.dart` takes three steps:

1. **Count.** Read each line, skip blank ones, convert the text to a number
   and add 1 to that number's count in a map (`{57: 6, 43: 5, ...}`).
2. **Rank.** Turn the map into a list of (ID, count) pairs and sort it by
   count, from highest to lowest.
3. **Multiply.** Take the first three pairs and multiply their IDs.

Two checks guard against bad input:

- If there are fewer than 3 different IDs, the program stops with an error.
- If 3rd and 4th place have the same count, the puzzle doesn't say which one
  to use. The program still prints an answer but warns you about the tie.

It runs in O(n + k log k) time, where n is the number of lines and k is the
number of different IDs: one pass to count, then a sort of the distinct IDs.

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# Check the solution against the example from the puzzle (prints 186276)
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
| `example.txt` | The example input from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
