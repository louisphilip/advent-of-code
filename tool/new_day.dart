// Starts a new Advent of Code day from the repo root:
//
//   dart run tool/new_day.dart 2027 1
//
// creates 2027/day01/ with the standard five files. If 2027/ doesn't exist
// yet, it also creates the year's package files and README first. It never
// overwrites anything that already exists.

// Gives us File, Directory, stderr and exit().
import 'dart:io';

/// The lint rules every year uses (kept in step with the newest year).
const lintsVersion = '^6.1.0';

/// Entry point: reads the year and day, then creates the files.
void main(List<String> args) {
  // Expect exactly two numbers: the year and the day.
  final year = args.isNotEmpty ? int.tryParse(args[0]) : null;
  final day = args.length > 1 ? int.tryParse(args[1]) : null;

  // Anything else: show how to use it and stop.
  if (args.length != 2 || year == null || day == null || year < 2015 || day < 1 || day > 25) {
    // Explain the expected arguments.
    stderr.writeln('Usage: dart run tool/new_day.dart <year> <day>   e.g. 2027 1');
    exit(64);
  }

  // Must be run from the repo root, where the year folders live.
  if (!File('LICENSE').existsSync() || !Directory('.github').existsSync()) {
    // Explain where to run it from.
    stderr.writeln('Run this from the root of the advent-of-code repo.');
    exit(1);
  }

  // Folder names: "2027" and "day01".
  final dayName = 'day${day.toString().padLeft(2, '0')}';
  final yearDir = Directory('$year');
  final dayDir = Directory('$year/$dayName');

  // Never overwrite a day that's already been started.
  if (dayDir.existsSync()) {
    // Say so and stop.
    stderr.writeln('${dayDir.path} already exists; nothing changed.');
    exit(1);
  }

  // A new year needs its package files first.
  if (!yearDir.existsSync()) createYear(year);

  // Then the day's own files.
  createDay(year, day, dayName);

  // Add the day to the year's index, if it has one.
  addToIndex(year, day, dayName);

  // Say what to do next.
  print('Created ${dayDir.path}/. Next: save your puzzle input as ${dayDir.path}/input.txt,\n'
      'put the example in example.txt, then fill in solve() in solution.dart.');
}

/// Writes [contents] to [path], creating folders as needed.
void write(String path, String contents) {
  // Create any missing folders, then the file.
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(contents);

  // Show what was created.
  print('  created $path');
}

/// Creates a year's package files: pubspec, lint settings, .gitignore, README.
void createYear(int year) {
  // The package description, so `dart analyze` and `pub` treat it as a project.
  write('$year/pubspec.yaml', '''
name: advent_of_code_$year
description: Advent of Code $year solutions in Dart, one folder per day.
publish_to: none

environment:
  sdk: ^3.5.0
dev_dependencies:
  lints: $lintsVersion
''');

  // The same recommended lint rules as every other year.
  write('$year/analysis_options.yaml', '''
# The same recommended lint rules as every other year.
include: package:lints/recommended.yaml
''');

  // Puzzle inputs are personal and shouldn't be published.
  write('$year/.gitignore', '''
# Puzzle inputs are personal: Advent of Code asks people not to share them.
input.txt
''');

  // The year's index page, with an empty table of days.
  write('$year/README.md', '''
# Advent of Code $year (Dart)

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

## Days

| Day | Puzzle | Key idea |
|-----|--------|----------|
''');
}

/// Creates a day's five starter files.
void createDay(int year, int day, String dayName) {
  // Where the files go.
  final dir = '$year/$dayName';

  // The solution: a solve() to fill in, and the usual file-reading main().
  write('$dir/solution.dart', '''
// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// Day $day: TODO puzzle title.
///
/// TODO: what the puzzle asks for, in a sentence.
int solve(List<String> lines) {
  // TODO: solve the puzzle.
  throw UnimplementedError('Day $day is not solved yet.');
}

/// Program entry point. `args` holds anything typed after the script name,
/// e.g. `dart run solution.dart example.txt` gives args = ['example.txt'].
void main(List<String> args) {
  // Use the file named on the command line, or input.txt if none was given.
  final path = args.isNotEmpty ? args.first : 'input.txt';

  // A handle to the file (this doesn't open or read it yet).
  final file = File(path);

  // If the file isn't there, explain why and stop.
  if (!file.existsSync()) {
    // Tell the user which file we looked for.
    stderr.writeln('Input file not found: \$path');

    // Exit code 1 signals failure to the shell.
    exit(1);
  }

  // Read every line of the file, solve the puzzle and print the answer.
  print(solve(file.readAsLinesSync()));
}
''');

  // The checker: reports TODO (without failing) until solve() is written.
  write('$dir/check_examples.dart', '''
// Gives us File and exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// Checks the solution against the puzzle's examples.
void main() {
  // How many checks gave the wrong answer.
  var failures = 0;

  // Records one check: prints PASS/FAIL and counts failures.
  void check(String name, Object? actual, Object? expected) {
    // Compare the two values.
    final ok = actual == expected;

    // Count it as a failure if they differ.
    if (!ok) failures++;

    // Print one line per check.
    print('\${ok ? 'PASS' : 'FAIL'} \$name: got \$actual, want \$expected');
  }

  // Until solve() is written, report TODO without failing.
  try {
    // TODO: replace null with the example's answer from the puzzle text.
    check('example', solve(File('example.txt').readAsLinesSync()), null);
  } on UnimplementedError {
    // Not solved yet: say so and stop (exit code 0, so CI stays green).
    print('TODO day $day is not solved yet.');
    return;
  }

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '\$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
''');

  // The walkthrough, with the usual sections to fill in.
  write('$dir/README.md', '''
# Advent of Code: Day $day, TODO title

> Want to work it out yourself first? `GUIDE.md` has questions and hints you
> can open one at a time, without spoilers.

## The puzzle

TODO

## The key idea

TODO

## How the solution works

TODO

## Checking against the examples

`check_examples.dart` checks:

- TODO

```sh
dart run check_examples.dart   # prints PASS for each, then "All checks pass."
```

## Running it

```sh
# The example from the puzzle
dart run solution.dart example.txt

# Solve your own puzzle input (save it as input.txt first)
dart run solution.dart
```

## Files

| File | What it is |
|------|------------|
| `solution.dart` | The solution, with a comment on every line |
| `GUIDE.md` | Questions and hints for solving it yourself (no spoilers) |
| `check_examples.dart` | Checks the solution against the puzzle's examples |
| `example.txt` | The example input from the puzzle text |
| `input.txt` | Your personal puzzle input (you add this; not committed) |
''');

  // The no-spoilers guide.
  write('$dir/GUIDE.md', '''
# Day $day guide: TODO title

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

TODO

## Things to think about

- TODO

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: TODO</summary>

TODO

</details>
''');

  // The example input, pasted in from the puzzle text.
  write('$dir/example.txt', '');
}

/// Adds a row for the new day to the year's README table of days.
void addToIndex(int year, int day, String dayName) {
  // The year's index page.
  final index = File('$year/README.md');

  // Only if it exists and has a table of days.
  if (!index.existsSync() || !index.readAsStringSync().contains('## Days')) return;

  // Add a row at the end; fill in the title and key idea once solved.
  index.writeAsStringSync('| [$day]($dayName) | TODO | TODO |\n', mode: FileMode.append);

  // Show what changed.
  print('  added day $day to ${index.path}');
}
