# Advent of Code: Day 2, Fulminating Farmland

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

Waypoints repeat in a cycle of six colors along a track:

```
roygbvroygbvroygbv...   (red, orange, yellow, green, blue, violet)
```

The robot starts on a **red** waypoint. Its program (the puzzle input) is a
string of color letters. For each letter, the robot moves forward to the
**very next** waypoint of that color. The answer is the total distance traveled.

## The key idea: you don't need the track

The track is just the same 6 colors over and over, so the robot only needs to
remember **which color it's standing on**. Number the colors 0 to 5:

| r | o | y | g | b | v |
|---|---|---|---|---|---|
| 0 | 1 | 2 | 3 | 4 | 5 |

The distance from color `position` to color `target` is:

```
distance = (target - position) mod 6
if distance == 0: distance = 6   # same color, so go a full lap
```

The `mod 6` handles wrapping round past violet. For example, going from violet
(5) to blue (4) gives (4 - 5) mod 6 = 5: v → r → o → y → g → b.

## Worked example: `obbvb`

| Instruction | From | To | Distance | Running total |
|-------------|------|----|----------|---------------|
| `o` | r (0) | o (1) | 1 | 1 |
| `b` | o (1) | b (4) | 3 | 4 |
| `b` | b (4) | b (4) | 0 → 6 | 10 |
| `v` | b (4) | v (5) | 1 | 11 |
| `b` | v (5) | b (4) | -1 mod 6 = 5 | **16** |

The solution matches all four examples from the puzzle:

| Program | Distance |
|---------|----------|
| `obbvb` | 16 |
| `roygbv` | 11 |
| `vbgyor` | 30 |
| `vvvvvv` | 35 |

## How the solution works

`solution.dart` keeps two numbers: `position` (the current color, starting at
0 for red) and `total`. For each letter in the program it:

1. Skips whitespace, such as the newline at the end of the file.
2. Looks up the letter's number, and stops with an error for unknown letters.
3. Works out the distance with the formula above and adds it to `total`.
4. Moves `position` to the new color.

It runs in O(n) time, one step per instruction, and uses constant memory.

## Running it

You need the Dart SDK (`dart --version` should work).

```sh
# Check the solution against the main example (prints 16)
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
| `example.txt` | The `obbvb` example from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this) |
