// Gives us Queue (for the brute-force search) and exitCode.
import 'dart:collection';
import 'dart:io';

// Gives us Random, to make test maps.
import 'dart:math';

// Reuse the real code, so we test exactly what runs.
import 'solution.dart';

/// The first example region, which the puzzle says needs 28 instructions.
const firstRegion = [
  '###################',
  '#@#...#@....#@....#',
  '#.#.#.#.###.#.#####',
  '#...#.#.#.#.#.#...#',
  '#.#####.#.#.#.#.#.#',
  '#....S#...#S#...#S#',
  '###################',
];

/// The slow, certain way: try every possible sequence of single-robot moves,
/// with robots really blocking each other, and return the fewest that end with
/// every robot on a shelter (or null if it can't be done).
///
/// This is a breadth-first search over "where every robot is". It's far too
/// slow for real inputs, but fine for tiny maps, which makes it a good judge.
int? bruteForce(List<String> region) {
  // How wide the map is, to turn (row, col) into one number: row * width + col.
  final width = region.first.length;

  // Every robot's starting tile, as one number each.
  final start = <int>[];

  // Look at every tile...
  for (var row = 0; row < region.length; row++) {
    // ...in every column...
    for (var col = 0; col < width; col++) {
      // ...and note the robots.
      if (region[row][col] == '@') start.add(row * width + col);
    }
  }

  // Robots are interchangeable, so a sorted list describes a situation fully.
  String key(List<int> robots) => (robots.toList()..sort()).join(',');

  // Situations already seen, and the number of moves to reach each.
  final seen = <String, int>{key(start): 0};

  // Situations to explore, fewest moves first.
  final queue = Queue<List<int>>.of([start]);

  // Explore until there's nothing left.
  while (queue.isNotEmpty) {
    // The next situation and how many moves it took.
    final robots = queue.removeFirst();
    final moves = seen[key(robots)]!;

    // Done if every robot is on a shelter (they can't share a tile).
    if (robots.every((tile) => region[tile ~/ width][tile % width] == 'S')) return moves;

    // Try moving each robot...
    for (var i = 0; i < robots.length; i++) {
      // ...in each of the four directions.
      for (final (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
        // Where it would end up.
        final r = robots[i] ~/ width + dr;
        final c = robots[i] % width + dc;

        // Not off the map, not onto a crystal.
        if (r < 0 || r >= region.length || c < 0 || c >= width || region[r][c] == '#') continue;

        // Not onto another robot.
        if (robots.contains(r * width + c)) continue;

        // The new situation after this move.
        final next = [...robots]..[i] = r * width + c;

        // Skip it if we've already been there.
        if (seen.containsKey(key(next))) continue;

        // Record it, one move further on.
        seen[key(next)] = moves + 1;

        // Explore it later.
        queue.add(next);
      }
    }
  }

  // Every situation explored and none worked.
  return null;
}

/// The fast answer, or null if it says there's no answer.
int? fast(List<String> region) {
  // Try the real solution...
  try {
    // ...and return its answer.
    return fewestInstructions(region);
  } on StateError {
    // It says there's no way to do it.
    return null;
  }
}

/// Checks the solution against the puzzle and the brute-force judge.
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

  // The first example region from the puzzle.
  check('first example region', fewestInstructions(firstRegion), 28);

  // The brute-force judge should agree on it too.
  check('first example region (brute force)', bruteForce(firstRegion), 28);

  // Multiplying regions: the puzzle's three answers multiply to 48384.
  // Using the first region three times instead checks the splitting and
  // multiplying: 28 * 28 * 28 = 21952.
  check('three regions multiplied', solve([...firstRegion, '', ...firstRegion, '', ...firstRegion]),
      BigInt.from(21952));

  // Hand-made corridors where robots are in each other's way.
  const corridors = {
    // Both robots go right; the front one must go first, or take the far one.
    'two robots, same direction': ['######', '#@@SS#', '######'],
    // Robots must go opposite ways.
    'two robots, opposite ways': ['######', '#S@@S#', '######'],
    // The nearest shelter for both is the same one.
    'competing for one shelter': ['#######', '#S.@@.#', '#####S#', '#######'],
    // A robot parked in a shelter sits on another robot's only route.
    'shelter blocking a corridor': ['#######', '#@.S.S#', '#######'],
  };

  // Each should match the brute-force judge.
  for (final MapEntry(key: name, value: region) in corridors.entries) {
    // Fast answer vs. the certain one.
    check(name, fast(region), bruteForce(region));
  }

  // Many random small maps, compared with the brute-force judge.
  final random = Random(2026);

  // How many random maps were tested, and how many agree.
  var tested = 0;
  var agreed = 0;

  // How many random maps to try.
  const trials = 300;

  // Make and test each map.
  for (var trial = 0; trial < trials; trial++) {
    // A small map, 3 to 5 rows and 3 to 6 columns.
    final height = 3 + random.nextInt(3);
    final width = 3 + random.nextInt(4);

    // About a quarter crystals, the rest paths.
    final tiles = [
      // Every tile in the map...
      for (var i = 0; i < height * width; i++) random.nextDouble() < 0.25 ? '#' : '.',
    ];

    // The path tiles, shuffled, to place robots and shelters on.
    final open = [for (var i = 0; i < tiles.length; i++) if (tiles[i] == '.') i]..shuffle(random);

    // 1 to 3 robots, and as many shelters or one more.
    final robots = 1 + random.nextInt(3);
    final shelters = robots + random.nextInt(2);

    // Skip maps too cramped to fit them.
    if (open.length < robots + shelters) continue;

    // Place the robots, then the shelters.
    for (var i = 0; i < robots; i++) {
      // Each robot goes on the next free path tile.
      tiles[open[i]] = '@';
    }
    for (var i = robots; i < robots + shelters; i++) {
      // Each shelter goes on the next free path tile after the robots.
      tiles[open[i]] = 'S';
    }

    // Turn the tiles into rows of text.
    final region = [for (var r = 0; r < height; r++) tiles.sublist(r * width, (r + 1) * width).join()];

    // The fast answer and the certain one.
    final (got, want) = (fast(region), bruteForce(region));

    // Count this map as tested.
    tested++;

    // Count agreements, and show any disagreement in full.
    if (got == want) {
      // They agree.
      agreed++;
    } else {
      // Show the map that broke it.
      print('Disagreement on:\n${region.join('\n')}\nfast: $got, brute force: $want');
    }
  }

  // Every tested map must agree (a few cramped maps are skipped, so the number
  // tested can be a little under 300).
  check('random maps agreeing with brute force', agreed, tested);

  // More robots than shelters has no answer.
  check('too few shelters', fast(['#####', '#@@S#', '#####']), null);

  // A robot walled off from every shelter has no answer.
  check('unreachable shelter', fast(['#####', '#@#S#', '#####']), null);

  // Summarise: all passed, or how many failed.
  print(failures == 0 ? 'All checks pass.' : '$failures failed.');

  // A non-zero exit code tells the shell (or CI) that something failed.
  exitCode = failures == 0 ? 0 : 1;
}
