// Gives us exitCode, so the shell can tell whether all checks passed.
import 'dart:io';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// The example instructions from the puzzle text.
const example = [
  'A is at 10606,13707',
  'B is +17,-161 from A',
  'C is -91,+60 from D',
  'E is at 10379,13888',
  'G is +0,-0 from H',
  'SHOVEL is between F and C',
  'F is at 9960,13817',
  'D is between E and B',
];

/// Checks the solution against the puzzle's examples and some tricky cases.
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

  // Runs [lines] and returns where [name] is, or the error message if it fails.
  String where(List<String> lines, String name) {
    // Try to work it out...
    try {
      // ...and return the position as "x,y".
      return format(Locations.parse(lines).locate(name));
    } on Error catch (e) {
      // StateError and similar: return the message so the check can show it.
      return 'error: $e';
    } on Exception catch (e) {
      // FormatException and similar: same idea.
      return 'error: $e';
    }
  }

  // The puzzle's walkthrough, one step at a time.
  check('B', where(example, 'B'), '10623,13546');
  check('D', where(example, 'D'), '10501,13717');
  check('C', where(example, 'C'), '10410,13777');
  check('SHOVEL', solve(example), '10185,13797');

  // The two small examples from the rules description.
  const rules = ['X is at 123,456', 'Y is -2,+8 from X', 'Z is between X and Y'];
  check('Y from X', where(rules, 'Y'), '121,464');
  check('Z between X and Y', where(rules, 'Z'), '122,460');

  // Halfway between 0,0 and 1,3 is 0.5,1.5: kept exactly, not rounded.
  check('halves', where(['P is at 0,0', 'Q is at 1,3', 'M is between P and Q'], 'M'), '0.5,1.5');

  // Halves can combine back into whole numbers: halfway between 0.5 and 1.5 is 1.
  check('halves becoming whole', where([
    'P is at 0,0', 'Q is at 1,1', 'M is between P and Q', // M = 0.5,0.5
    'N is +1,+1 from M', // N = 1.5,1.5
    'W is between M and N', // W = 1,1
  ], 'W'), '1,1');

  // Negative fractions print with the sign in the right place.
  check('negative halves', where(['P is at 0,0', 'Q is at -1,-5', 'M is between P and Q'], 'M'), '-0.5,-2.5');

  // An instruction pointing at an undefined location only matters if needed.
  // (G -> H in the example is never needed, and SHOVEL still works above.)
  check('undefined location when needed', where(example, 'G').startsWith('error'), true);

  // Instructions that go round in a circle have no answer.
  check('circle is rejected', where(['A is +1,+1 from B', 'B is between A and C', 'C is at 0,0'], 'A').startsWith('error'), true);

  // Real inputs describe some locations twice, where one way is a dead end.
  // Like TNFH in the real input: one route needs PHM (never defined), the
  // other needs SFKNF (defined). The working route should be used.
  check('dead-end alternative is skipped', where([
    'T is -141,-148 from P', // P is never defined: a dead end
    'T is -141,-148 from S', // S is defined: this one works
    'S is at 1000,1000',
  ], 'T'), '859,852');

  // The dead end can come second, too: order mustn't matter.
  check('dead end listed second', where([
    'S is at 1000,1000',
    'T is -141,-148 from S',
    'T is -141,-148 from P',
  ], 'T'), '859,852');

  // Two routes that both work and agree are fine.
  check('agreeing descriptions', where([
    'A is at 0,0', 'B is at 4,4', 'M is between A and B', 'M is +2,+2 from A',
  ], 'M'), '2,2');

  // Two routes that both work but disagree have no single answer.
  check('disagreeing descriptions are rejected',
      where(['A is at 0,0', 'A is at 1,1'], 'A').startsWith('error'), true);

  // Names must be capital letters only, so spell numbers with letters:
  // each digit 0-9 becomes A-J, e.g. 120 -> "BCA".
  String letters(int i) => String.fromCharCodes('$i'.codeUnits.map((c) => c - 48 + 65));

  // A very long chain: each location is +1,-1 from the one before it.
  // A function that calls itself for each step could overflow the call stack.
  const chain = 200000;
  final long = [
    // The start of the chain.
    'A is at 0,0',
    // Every later location builds on the one before.
    for (var i = 1; i <= chain; i++) '${letters(i)} is +1,-1 from ${letters(i - 1)}',
  ];
  check('chain of $chain instructions', where(long, letters(chain)), '$chain,-$chain');

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
