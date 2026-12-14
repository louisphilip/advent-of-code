// Gives us exitCode, so the shell can tell whether all examples passed.
import 'dart:io';

// Reuse the real solve() function, so we test exactly the code that runs.
import 'solution.dart';

/// Every example map from the puzzle text, paired with its expected count.
const examples = <(List<String>, int)>[
  // The first four maps each contain one square.
  (['#...#', '.....', '.....', '.....', '#...#'], 1),
  (['.#..#', '.....', '.....', '.#..#', '.....'], 1),
  (['.....', '.....', '.##..', '.##..', '.....'], 1),
  (['#.###', '.##.#', '##.##', '.#.#.', '.##.#'], 1),
  // The next four maps each contain two squares.
  (['#..#', '.##.', '.##.', '#..#'], 2),
  (['#...#', '.....', '..#.#', '.....', '#.#.#'], 2),
  (['#...#..', '.......', '..#...#', '.......', '#...#..', '.......', '..#...#'], 2),
  (['.##..', '.##.#', '.....', '#.##.', '..##.'], 2),
  // Four small squares and one large one.
  (['#.#.#', '.....', '#.#.#', '.....', '#.#.#'], 5),
  // A 5x5 block of trees: 16 + 9 + 4 + 1 squares of sizes 1 to 4.
  (['#####', '#####', '#####', '#####', '#####'], 30),
];

/// Runs every example and reports which pass and which fail.
void main() {
  // How many examples gave the wrong answer.
  var failures = 0;

  // Go through the examples, numbering them from 1 for the report.
  for (var i = 0; i < examples.length; i++) {
    // Split the record into the map and the answer the puzzle expects.
    final (grid, expected) = examples[i];

    // Run the real solution on this map.
    final actual = solve(grid);

    // Compare the result with the expected answer.
    final ok = actual == expected;

    // Count the example as a failure if the answers differ.
    if (!ok) failures++;

    // Print one line per example, e.g. "PASS example 1: got 1, want 1".
    print('${ok ? 'PASS' : 'FAIL'} example ${i + 1}: got $actual, want $expected');
  }

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All ${examples.length} examples pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
