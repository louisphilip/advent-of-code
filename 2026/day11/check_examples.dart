// Gives us exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// Checks the solution against every example in the puzzle text.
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

  // Runs [program] starting from [start] and returns the result as an int.
  int runFrom(int start, List<String> program) => run(program, BigInt.from(start)).toInt();

  // The single-instruction examples from the rules.
  check('11 then acc + -3', runFrom(11, ['acc = acc + -3']), 8);
  check('8 then 93 - acc', runFrom(8, ['acc = 93 - acc']), 85);
  check('90 then +10 if < 100', runFrom(90, ['acc = acc + 10 if acc < 100']), 100);
  check('...run a second time does nothing', runFrom(90, ['acc = acc + 10 if acc < 100', 'acc = acc + 10 if acc < 100']), 100);

  // Both conditions, on both sides of the limit (equal means "not less/greater").
  check('if acc > Y, when equal', runFrom(5, ['acc = acc + 1 if acc > 5']), 5);
  check('if acc > Y, when greater', runFrom(6, ['acc = acc + 1 if acc > 5']), 7);
  check('if acc < Y, when equal', runFrom(5, ['acc = 100 - acc if acc < 5']), 5);
  check('if acc < Y, when less', runFrom(4, ['acc = 100 - acc if acc < 5']), 96);

  // Negative limits.
  check('negative limit', runFrom(-10, ['acc = acc + 1 if acc < -5']), -9);

  // The full example program, on item 2026.
  check('example program on 2026', solve(File('example.txt').readAsLinesSync()), BigInt.from(3545));

  // Numbers far beyond a normal int stay exact.
  check('huge numbers', run(['acc = acc + 9223372036854775807', 'acc = acc + 9223372036854775807'], BigInt.zero),
      BigInt.parse('18446744073709551614'));

  // Anything else is rejected rather than skipped.
  try {
    // Multiplication isn't one of the two instructions.
    run(['acc = acc * 2'], BigInt.one);

    // Getting here means no error was raised.
    check('unknown instruction is rejected', 'no error', 'an error');
  } on FormatException {
    // The error we wanted.
    check('unknown instruction is rejected', 'an error', 'an error');
  }

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
