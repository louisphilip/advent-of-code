// Gives us exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Reuse the real functions, so we test exactly the code that runs.
import 'solution.dart';

/// Runs the puzzle's examples and reports which pass and which fail.
void main() {
  // How many checks gave the wrong answer.
  var failures = 0;

  // Records one check: prints PASS/FAIL and counts failures.
  void check(String name, Object actual, Object expected) {
    // Compare the two values.
    final ok = actual == expected;

    // Count it as a failure if they differ.
    if (!ok) failures++;

    // Print one line per check.
    print('${ok ? 'PASS' : 'FAIL'} $name: got $actual, want $expected');
  }

  // Each button example from the puzzle: (label, screen before, screen after).
  const buttonExamples = <(String, int, int)>[
    ('3', 0, 3), ('3', 3, 33),
    ('*11', 0, 0), ('*11', 123, 1353),
    ('/7', 118, 16), ('/7', 16, 2),
    ('1->8', 101, 808), ('0->8', 0, 8),
    ('oct', 123, 173), ('oct', 173, 255),
    ('bksp', 26, 2), ('bksp', 2, 0), ('bksp', 0, 0),
  ];

  // Check each button on its own.
  for (final (label, before, after) in buttonExamples) {
    // Build the real button and press it once.
    final result = parseButton(label)(BigInt.from(before));

    // Compare with what the puzzle says should appear.
    check('[$label] on $before', result, BigInt.from(after));
  }

  // The example microwave's buttons.
  final buttons = parseButtons('[9] [*9] [/2] [1->9] [oct] [bksp]');

  // The puzzle lists every number reachable in at most three presses.
  const expectedNumbers = [
    0, 1, 2, 4, 5, 8, 9, 11, 13, 36, 40, 49, 81, 89, 99,
    119, 121, 143, 729, 819, 891, 999,
  ];

  // Compare the two lists, sorted so the order doesn't matter.
  final found = reachable(buttons, maxPresses).map((n) => n.toInt()).toList()..sort();

  // Lists don't compare by contents with ==, so compare their text instead.
  check('reachable numbers', found.toString(), expectedNumbers.toString());

  // And the final answer for the example.
  check('sum', solve('[9] [*9] [/2] [1->9] [oct] [bksp]'), BigInt.from(4268));

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
