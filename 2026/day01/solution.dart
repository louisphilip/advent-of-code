// Gives us File (to read the input), stdout/stderr (to print) and exit().
import 'dart:io';

/// Day 1: Dusty Shed.
///
/// Takes the puzzle input as a list of lines (one container ID per line),
/// finds the three IDs that appear most often, and returns their product.
int solve(List<String> lines) {
  // A map from ID -> how many times we've seen it, e.g. {57: 6, 43: 5, ...}.
  final counts = <int, int>{};

  // Go through every line of the input, one at a time.
  for (final line in lines) {
    // Remove surrounding whitespace (spaces, \r from Windows line endings).
    final trimmed = line.trim();

    // Skip empty lines, such as the blank line at the end of most input files.
    if (trimmed.isEmpty) continue;

    // Turn the text "57" into the number 57.
    final id = int.parse(trimmed);

    // Add 1 to this ID's count; `?? 0` means "start at 0 if never seen before".
    counts[id] = (counts[id] ?? 0) + 1;
  }

  // Turn the map into a list of (ID, count) pairs so we can sort it.
  final ranked = counts.entries.toList()
    // `..` (cascade) calls sort on the list and still hands back the list.
    // Comparing b to a (not a to b) sorts from the highest count to the lowest.
    ..sort((a, b) => b.value.compareTo(a.value));

  // We need at least three different IDs to pick a "top three".
  if (ranked.length < 3) {
    // Stop with a clear error instead of returning a misleading answer.
    throw StateError('Need at least 3 distinct IDs, found ${ranked.length}.');
  }

  // If 3rd and 4th place have the same count, the "top three" is ambiguous.
  if (ranked.length > 3 && ranked[2].value == ranked[3].value) {
    // Warn on stderr, so the warning doesn't mix with the answer on stdout.
    stderr.writeln('Warning: tie for third place '
        '(${ranked[2].key} and ${ranked[3].key} both appear '
        '${ranked[2].value} times).');
  }

  // Keep the first three pairs, then multiply their IDs together:
  // fold starts with 1 and multiplies each ID into the running product.
  return ranked.take(3).fold(1, (product, e) => product * e.key);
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
    stderr.writeln('Input file not found: $path');

    // Exit code 1 signals failure to the shell.
    exit(1);
  }

  // Read every line of the file, solve the puzzle and print the answer.
  print(solve(file.readAsLinesSync()));
}
