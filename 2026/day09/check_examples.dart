// Gives us exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// Checks the solution against every example in the puzzle.
void main() {
  // How many checks gave the wrong answer.
  var failures = 0;

  // Records one check: prints PASS/FAIL and counts failures.
  void check(String name, Object? actual, Object? expected) {
    // Compare the two values.
    final ok = actual == expected;

    // Count it as a failure if they differ.
    if (!ok) failures++;

    // Print one line per check (grids go on their own lines to stay readable).
    print('${ok ? 'PASS' : 'FAIL'} $name${ok ? '' : ':\n got:\n$actual\n want:\n$expected'}');
  }

  // The first example sketch.
  const first = ['...#..', '......', 'F...F.', 'L..7..', '......', '...#..'];

  // The puzzle's first deductions: top-left must be F, the tile left of the
  // top obstruction must be 7, and the tile between them must be -.
  check('first deductions', draw(deduce(parse(first))).split('\n').first.substring(0, 3), 'F-7');

  // The fully deduced grid the puzzle shows for the first example.
  check('first example grid', draw(deduce(parse(first))), [
    'F-7#F7',
    'L.....',
    'F..JF.',
    'L..7..',
    'F.....',
    'L-J#LJ',
  ].join('\n'));

  // Its total print time.
  check('first example total (290521)', solve(first), 290521);

  // The tiny, undamaged mainboard.
  check('tiny mainboard total (50104)', solve(['F-7', '|#|', 'L-J']), 50104);

  // The larger example sketch.
  const larger = [
    '..........',
    '.|.F..|...',
    '..|....-..',
    '...L.F-..J',
    'L...#...-.',
    '.....-...|',
    '..7#L..|..',
    '|.........',
    '..||..-.-.',
    '..........',
  ];

  // The fully deduced grid the puzzle shows for it.
  check('larger example grid', draw(deduce(parse(larger))), [
    'F7F-.....7',
    '|||F..|L..',
    '..||FJL-..',
    '...LJF-..J',
    'L..7#L..-7',
    'F..JF-.F7|',
    '|F7#L..|||',
    '|||F...JLJ',
    '||||..---7',
    'LJLJL----J',
  ].join('\n'));

  // Its total print time.
  check('larger example total (1853455)', solve(larger), 1853455);

  // The position factor from the puzzle: a J in the bottom-right corner of a
  // board 26 tall and 3 wide takes 13 * (1 + 25 + 2000) = 26338 microseconds.
  // Score a grid where that J is the only trace (everything else blocked).
  final j = 1 << shapes.indexWhere((shape) => shape.symbol == 'J');
  check('position factor example (26338)',
      printTime([for (var row = 0; row < 26; row++) [obstruction, obstruction, row == 25 ? j : obstruction]]),
      26338);

  // A sketch that contradicts itself (an F pointing off the edge) is rejected.
  try {
    // An F in the bottom row would need to connect below the board.
    solve(['..', 'F.']);

    // Getting here means no error was raised.
    check('impossible sketch is rejected', 'no error', 'an error');
  } on StateError {
    // The error we wanted.
    check('impossible sketch is rejected', 'an error', 'an error');
  }

  // Rows of different widths are rejected.
  try {
    // The second row is shorter than the first.
    solve(['...', '..']);

    // Getting here means no error was raised.
    check('ragged rows are rejected', 'no error', 'an error');
  } on FormatException {
    // The error we wanted.
    check('ragged rows are rejected', 'an error', 'an error');
  }

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
