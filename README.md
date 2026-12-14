# Advent of Code in Dart 🎄

My solutions to [Advent of Code](https://adventofcode.com), written in Dart, one
folder per year.

| Year | Days | Layout |
|------|------|--------|
| [2024](2024) | 1–3 | One Dart package: `lib/dayNN.dart`, run together with `dart run` |
| [2026](2026) | 1–12 | One folder per day, each with a commented solution, walkthrough, hints and example checks |

## Layout

```
advent-of-code/
├── 2024/                 the 2024 project, as it was
│   ├── lib/  bin/  test/  inputs/
│   └── README.md
├── 2026/                 one folder per day (the layout for new years)
│   ├── day01/
│   │   ├── solution.dart          commented solution
│   │   ├── README.md              walkthrough
│   │   ├── GUIDE.md               questions and hints, no spoilers
│   │   ├── check_examples.dart    checks the puzzle's examples
│   │   └── example.txt            the example input
│   ├── ...
│   └── README.md         index of the year's days
├── tool/new_day.dart     starts a new day (and a new year)
└── .github/workflows/    checks every year on each push
```

Each year is its own small Dart package, so years never interfere with each
other, and each can be analyzed and run on its own.

## Running a day

You need the [Dart SDK](https://dart.dev/get-dart) (`dart --version`).

```sh
cd 2026/day01
dart run solution.dart example.txt   # the puzzle's example
dart run solution.dart               # your input, saved as input.txt
dart run check_examples.dart         # check against the examples
```

For 2024, run everything from its folder: `cd 2024 && dart run`.

## Starting a new day

From the repo root:

```sh
dart run tool/new_day.dart 2027 1
```

This creates `2027/day01/` with the five standard files, ready to fill in, and
adds the day to `2027/README.md`. The first time a year is used, it also
creates the year's folder, package files, `.gitignore` and index. It never
overwrites a day that already exists.

Until `solve()` is written, the new day's checker prints `TODO` without
failing, so pushing a day that isn't finished won't break the checks.

## Puzzle inputs

From 2026 on, puzzle inputs aren't committed: Advent of Code asks people not
to share them, and each year's `.gitignore` leaves out `input.txt`. Save your
own input as `input.txt` in a day's folder to run it. (The 2024 inputs were
committed before this, and are still in `2024/inputs/`.)

## Automatic checks

On every push and pull request to `main`, GitHub Actions finds every year
folder and checks each one as a separate job:

- `dart analyze` with the recommended lint rules,
- `dart test` and `dart run`, for years with `test/` or `bin/` (2024),
- every day's `check_examples.dart`, or its solution on `example.txt` if it
  has no checker.

New years are included automatically.

## License

Apache License 2.0: see [LICENSE](LICENSE).
