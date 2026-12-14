// Gives us exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Gives us Random, to build shuffled test grids.
import 'dart:math';

// Reuse the real functions, so we test exactly the code that runs.
import 'solution.dart';

/// The example manual from the puzzle text.
const example = ['7-8', '6-9,8', '1-4,6', '5-7,6,2', '9-2,4', '3-1', '8-3'];

/// Checks the solution against the puzzle's example and some larger grids.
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
    print('${ok ? 'PASS' : 'FAIL'} $name: got $actual, want $expected');
  }

  // Read the example manual.
  final wires = parse(example);

  // Every light should be in the map, including 4, which has no line of its own.
  check('number of lights', wires.length, 9);

  // Wires work both ways: the manual says 1-4, so 4 must list 1 too.
  check('light 4 knows about light 1', wires[4]?.contains(1), true);

  // The middle light is wired to four others.
  check('neighbours of 6', (wires[6]!.toList()..sort()).toString(), '[1, 5, 8, 9]');

  // The puzzle says the middle light in the example is 6.
  check('example middle light', findMiddle(wires), 6);

  // The example is tiny, so also try bigger grids with shuffled IDs.
  // A fixed seed means the "random" grids are the same on every run.
  final random = Random(2026);

  // Try odd widths from 5 up to 51.
  for (final width in [5, 7, 11, 51]) {
    // Give every grid position a random, unique ID: 1..width*width, shuffled.
    final ids = List.generate(width * width, (i) => i + 1)..shuffle(random);

    // The ID of the light at a given row and column.
    int idAt(int row, int col) => ids[row * width + col];

    // Build manual lines, listing each wire only once (right and down).
    final lines = [
      // Visit every position in the grid...
      for (var row = 0; row < width; row++)
        for (var col = 0; col < width; col++)
          // ...and write "light-neighbours" for the lights to its right and below.
          '${idAt(row, col)}-${[
            if (col + 1 < width) idAt(row, col + 1),
            if (row + 1 < width) idAt(row + 1, col),
          ].join(',')}',
    ]
      // The bottom-right light has no right/down neighbours, so drop "id-".
      ..removeWhere((line) => line.endsWith('-'));

    // Shuffle the lines too, so their order gives nothing away.
    lines.shuffle(random);

    // The true middle is at row width ~/ 2, column width ~/ 2.
    final middle = idAt(width ~/ 2, width ~/ 2);

    // The solution should find it from the wires alone.
    check('shuffled ${width}x$width grid', solve(lines), middle);
  }

  // A 4 x 4 grid has no single middle, so it should be rejected.
  try {
    // 16 lights in a line still makes 16 lights, which is a perfect square.
    solve([for (var i = 1; i < 16; i++) '$i-${i + 1}']);

    // Getting here means no error was raised.
    check('even width is rejected', 'no error', 'an error');
  } on FormatException {
    // The error we wanted.
    check('even width is rejected', 'an error', 'an error');
  }

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
