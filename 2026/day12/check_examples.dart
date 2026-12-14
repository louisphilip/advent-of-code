// Gives us File and exitCode.
import 'dart:io';

// Gives us Uint8List and Int32List: compact arrays for the big brute-force map.
import 'dart:typed_data';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// The slow, certain way: build the whole map cell by cell, then search it.
///
/// Builds T in recursive mode, expands it [expansions] times, deploys every
/// room in mundane mode, and returns the fewest steps from any floor cell in
/// the leftmost column to any floor cell in the rightmost column (null if
/// there's no way across). Only possible for small sizes: one expansion of
/// 19 x 19 rooms is already 47 million cells.
int? bruteForce(Map<String, Room> rooms, int expansions) {
  // Room size (19 in the real input).
  final size = rooms['T']!.mundane.length;

  // Start with T's recursive grid of room names.
  var names = rooms['T']!.recursive;

  // Each expansion replaces every name with that room's recursive grid.
  for (var e = 0; e < expansions; e++) {
    // The expanded grid: size times bigger in each direction.
    names = [
      // For every row of names...
      for (final row in names)
        // ...each of the room's rows becomes one row of the bigger grid.
        for (var r = 0; r < size; r++) row.split('').map((name) => rooms[name]!.recursive[r]).join(),
    ];
  }

  // The final map's width: every name becomes a size x size mundane room.
  final width = names.length * size;

  // The map as one long array: 1 = floor, 0 = wall. Row-major order.
  final floor = Uint8List(width * width);

  // Fill in every room's mundane grid.
  for (var nr = 0; nr < names.length; nr++) {
    // Every name in this row...
    for (var nc = 0; nc < names.length; nc++) {
      // ...is deployed in mundane mode.
      final mundane = rooms[names[nr][nc]]!.mundane;

      // Copy each of its cells into place.
      for (var r = 0; r < size; r++) {
        // Every column of that row.
        for (var c = 0; c < size; c++) {
          // Mark floor cells.
          if (mundane[r][c] == '.') floor[(nr * size + r) * width + nc * size + c] = 1;
        }
      }
    }
  }

  // Breadth-first search from every floor cell in the leftmost column at once.
  final seen = Uint8List(width * width);
  var frontier = Int32List.fromList([for (var r = 0; r < width; r++) if (floor[r * width] == 1) r * width]);

  // Mark the starting cells as seen.
  for (final cell in frontier) {
    seen[cell] = 1;
  }

  // Each round of the search is one more step.
  for (var stepsTaken = 0; frontier.isNotEmpty; stepsTaken++) {
    // Cells reached in the next round.
    final next = <int>[];

    // Look past every cell reached in this round.
    for (final cell in frontier) {
      // Reaching the rightmost column means we're across.
      if (cell % width == width - 1) return stepsTaken;

      // The cell's row and column.
      final (r, c) = (cell ~/ width, cell % width);

      // Up, right, down and left, if they're on the map.
      for (final n in [if (r > 0) cell - width, if (c < width - 1) cell + 1, if (r < width - 1) cell + width, if (c > 0) cell - 1]) {
        // Only new floor cells.
        if (floor[n] == 1 && seen[n] == 0) {
          // Mark it so it's only reached once...
          seen[n] = 1;

          // ...and look past it next round.
          next.add(n);
        }
      }
    }

    // Move on to the next round.
    frontier = Int32List.fromList(next);
  }

  // The search ran out without reaching the right edge.
  return null;
}

/// Checks the level-by-level method against brute force and other checks.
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

  // Use the real input: the puzzle's example grids aren't saved in this folder.
  final inputFile = File('input.txt');

  // Puzzle inputs aren't shared, so explain what's needed if it's missing.
  if (!inputFile.existsSync()) {
    // Say what to do instead of crashing.
    print('SKIP these checks need your puzzle input: save it as input.txt in this folder.');

    // Not a failure, just nothing to check yet.
    return;
  }

  // Read the whole input.
  final input = inputFile.readAsStringSync();
  final rooms = parse(input);

  // No expansions (361 x 361) and one expansion (6859 x 6859, 47 million
  // cells): the most brute force can build.
  for (final expansions in [0, 1]) {
    // How long the brute force takes, for interest.
    final timer = Stopwatch()..start();

    // The certain answer...
    final slow = bruteForce(rooms, expansions);

    // ...against the level-by-level one.
    check('$expansions expansion(s): level-by-level vs brute force (${timer.elapsed.inSeconds}s)',
        solve(input, expansions: expansions), slow);
  }

  // Overflow: Dart ints wrap round silently above about 9.2 x 10^18. Check the
  // biggest distance at the deepest level stays far below that.
  var distances = mundaneDistances(rooms);
  for (var level = 1; level <= 9; level++) {
    // One level up, the same way solve() does it.
    distances = nextLevel(rooms, distances);
  }

  // The largest door-to-door distance of any room at level 9.
  final largest = distances.values.expand((rows) => rows.expand((row) => row.whereType<int>())).reduce((a, b) => a > b ? a : b);
  check('largest level-9 distance ($largest) is far from overflow', largest < 1e17, true);

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
