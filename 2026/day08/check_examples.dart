// Gives us exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Gives us Random, to make test seeds.
import 'dart:math';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// The slow, obvious way: actually build the string, step by step, until it
/// has at least [minLength] letters. Used to double-check the fast way.
String build(String seed, int minLength) {
  // StringBuffer is Dart's efficient way to keep adding to a string.
  final text = StringBuffer(seed);

  // Step numbers start at 1.
  var step = 1;

  // Keep extending until the string is long enough.
  while (text.length < minLength) {
    // Read the current string.
    final current = text.toString();

    // The `step` letters starting at letter number `step` (from 0: step - 1).
    final copied = current.substring(step - 1, 2 * step - 1);

    // Add them in reverse order.
    text.write(copied.split('').reversed.join());

    // On to the next step.
    step++;
  }

  // The finished string.
  return text.toString();
}

/// Checks the solution against the puzzle's example and the slow version.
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

  // The strings the puzzle shows after steps 1 to 4 and after step 11.
  const shown = {
    1: 'abcdea',
    2: 'abcdeacb',
    3: 'abcdeacbedc',
    4: 'abcdeacbedccaed',
    11: 'abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc',
  };

  // Rebuild each one with the fast letter lookup and compare.
  for (final MapEntry(key: step, value: expected) in shown.entries) {
    // Read the same number of letters as the puzzle shows, one by one.
    final fast = [for (var i = 0; i < expected.length; i++) letterAt('abcde', BigInt.from(i))].join();

    // They should match exactly.
    check('string after step $step', fast, expected);
  }

  // The example's answer.
  check('example password', solve('Seed: abcde\nPassword start: 60\nPassword length: 8'), 'dceacbed');

  // Compare fast and slow on random seeds, letter by letter.
  final random = Random(2026);

  // A few seed lengths, including short ones.
  for (final seedLength in [2, 3, 5, 9, 26]) {
    // A random seed of that length using letters a to z.
    final seed = String.fromCharCodes([for (var i = 0; i < seedLength; i++) 97 + random.nextInt(26)]);

    // The slow version, 50,000 letters long.
    final slow = build(seed, 50000);

    // The fast version, letter by letter, for the same positions.
    final fast = [for (var i = 0; i < slow.length; i++) letterAt(seed, BigInt.from(i))].join();

    // Every letter should match.
    check('seed "$seed", first ${slow.length} letters', fast == slow, true);
  }

  // Square roots, including exact squares and the numbers either side.
  for (final n in [0, 1, 2, 3, 4, 8, 9, 10, 99, 100, 101, 1 << 40]) {
    // The rounded-down square root, the slow way.
    final expected = sqrt(n).floor();

    // Should match the BigInt version.
    check('squareRoot($n)', squareRoot(BigInt.from(n)).toInt(), expected);
  }

  // A huge start, far beyond what could ever be built in memory.
  // There's nothing slow to compare with, so just check it finishes quickly.
  final timer = Stopwatch()..start();
  final huge = solve('Seed: abcde\nPassword start: ${BigInt.from(10).pow(40)}\nPassword length: 1000');
  check('start 10^40 gives 1000 letters', huge.length, 1000);
  check('start 10^40 finishes in under a second', timer.elapsedMilliseconds < 1000, true);

  // A one-letter seed can't be extended past step 1 (step 2 needs 2 letters
  // starting at the 2nd, but there are only 2 letters in total).
  try {
    // Ask for a letter that would need step 2.
    letterAt('a', BigInt.from(2));

    // Getting here means no error was raised.
    check('too-short seed is rejected', 'no error', 'an error');
  } on StateError {
    // The error we wanted.
    check('too-short seed is rejected', 'an error', 'an error');
  }

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
