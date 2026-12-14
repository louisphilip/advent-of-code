// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// Day 3: Foggy Forest.
///
/// Takes the map as a list of lines ('#' = tree, '.' = ground) and returns how
/// many grid-aligned squares have a tree on all four corners.
int solve(List<String> lines) {
  // Drop surrounding whitespace and blank lines, keeping only the map rows.
  final grid = lines.map((line) => line.trim()).where((l) => l.isNotEmpty).toList();

  // Check every row so a typo in the input can't quietly change the answer.
  for (final row in grid) {
    // A valid row contains only '#' and '.' characters.
    if (!RegExp(r'^[#.]+$').hasMatch(row)) {
      // Stop with a clear error that shows the bad row.
      throw FormatException('Unexpected character in row "$row".');
    }
  }

  // True if (row, col) is inside the map and holds a tree.
  // Checking the bounds first means we never read past the edge of the map.
  bool isTree(int row, int col) =>
      row < grid.length && col < grid[row].length && grid[row][col] == '#';

  // The running count of squares found.
  var count = 0;

  // Treat each row as the possible top edge of a square.
  for (var row = 0; row < grid.length; row++) {
    // The column numbers of every tree in this row, e.g. '#.#.#' -> [0, 2, 4].
    final trees = [
      // Walk along the row, one column at a time...
      for (var col = 0; col < grid[row].length; col++)
        // ...and keep the column only if it holds a tree.
        if (grid[row][col] == '#') col,
    ];

    // Pick a tree to be the top-left corner...
    for (var i = 0; i < trees.length; i++) {
      // ...and a tree further right in the same row to be the top-right corner.
      for (var j = i + 1; j < trees.length; j++) {
        // The gap between the two top corners is the square's side length.
        final side = trees[j] - trees[i];

        // The bottom corners sit exactly `side` rows below the top corners.
        if (isTree(row + side, trees[i]) && isTree(row + side, trees[j])) {
          // All four corners are trees, so this is a square.
          count++;
        }
      }
    }
  }

  // Every square has exactly one top edge, so each one was counted once.
  return count;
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
