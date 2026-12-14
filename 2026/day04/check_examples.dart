// Gives us exitCode, so the shell can tell whether all examples passed.
import 'dart:io';

// Reuse the real functions, so we test exactly the code that runs.
import 'solution.dart';

/// Every example barcode from the puzzle text, paired with its expected count.
const examples = <(String, int)>[
  // Repeating "rgb" covers it.
  ('rgbrgbrgbr', 3),
  // "vr" gives "vrv", matching the known r and v.
  ('?rv', 2),
  // "ovyvo" gives "ovyvoovy".
  ('o??v???y', 5),
  // "bvbg" gives "bvbgbvbg".
  ('??bg?v??', 4),
  // Only one known color, so "b" alone is enough.
  ('??b?????', 1),
  // Nothing is readable, so any single color works.
  ('???', 1),
];

/// Runs every example and reports which pass and which fail.
void main() {
  // How many checks gave the wrong answer.
  var failures = 0;

  // Check each barcode on its own.
  for (final (barcode, expected) in examples) {
    // Run the real per-barcode function.
    final actual = shortestPattern(barcode);

    // Count it as a failure if the answers differ.
    if (actual != expected) failures++;

    // Print one line per barcode, e.g. "PASS ?rv: got 2, want 2".
    print('${actual == expected ? 'PASS' : 'FAIL'} $barcode: got $actual, want $expected');
  }

  // Then check the total over the whole list, which is the puzzle's answer.
  final total = solve([for (final (barcode, _) in examples) barcode]);

  // The puzzle says the example list needs 16 instructions in total.
  if (total != 16) failures++;

  // Report the total check.
  print('${total == 16 ? 'PASS' : 'FAIL'} total: got $total, want 16');

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
