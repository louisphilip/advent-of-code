# Advent of Code 2026 (Dart)

Each day has its own folder with the same five files:

| File | What it is |
|------|------------|
| `solution.dart` | The solution, with a comment on every line |
| `README.md` | A walkthrough: the key idea, a worked example and how the code works |
| `GUIDE.md` | Questions and hints to solve it yourself, without spoilers |
| `check_examples.dart` | Checks the solution against the puzzle's examples (and more) |
| `example.txt` | The main example input from the puzzle |

Puzzle inputs aren't included: Advent of Code asks people not to share them.
Save your own as `input.txt` in a day's folder, then run it from there:

```sh
cd day01
dart run solution.dart          # solves input.txt
dart run check_examples.dart    # checks against the examples
```

Only the Dart SDK is needed to run them. The one package, `lints`, is only used
by `dart analyze`.

## Days

| Day | Puzzle | Key idea |
|-----|--------|----------|
| [1](day01) | Dusty Shed | Count each ID, multiply the three most common |
| [2](day02) | Fulminating Farmland | Only the current color matters; distance is `(target - current) % 6` |
| [3](day03) | Foggy Forest | Two trees in a row fix the whole square |
| [4](day04) | Perilous Pier | Position `i` is printed by instruction `i % length`; try lengths shortest first |
| [5](day05) | Rhythmic Factory | Three presses: try every button on every number, round by round |
| [6](day06) | Obscured Airfield | Corners have 2 neighbours; the middle is equally far from all four |
| [7](day07) | Lava Flows | Work forwards from fixed positions; exact halves with power-of-2 fractions |
| [8](day08) | Word Pass | Trace each password letter back to the seed instead of building the string |
| [9](day09) | Peaceful Parlor | Neighbours must agree; cross off shapes until nothing changes |
| [10](day10) | Icy Expanse | Blocking never costs extra, so it's an assignment problem (Hungarian algorithm) |
| [11](day11) | Sprawling Warehouse | Straight simulation, with `BigInt` and careful conditions |
| [12](day12) | Unfathomable Workshop | Every room is a pipe at every size; build distances level by level |
