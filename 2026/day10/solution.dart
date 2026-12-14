// Gives us Queue, a list you can add to at the back and take from the front.
import 'dart:collection';

// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// A tile position on the map: (row, column), counting from 0.
typedef Tile = (int, int);

/// Day 10: Icy Expanse.
///
/// Takes the map of every region and returns the minimum number of
/// instructions for each region, all multiplied together.
BigInt solve(List<String> lines) => splitRegions(lines)
    // Work out each region's minimum number of instructions...
    .map(fewestInstructions)
    // ...and multiply them together. BigInt so a big product can't overflow.
    .fold(BigInt.one, (product, moves) => product * BigInt.from(moves));

/// Splits the input into regions, which are separated by blank lines.
List<List<String>> splitRegions(List<String> lines) {
  // The finished regions.
  final regions = <List<String>>[];

  // The rows of the region we're currently reading.
  var current = <String>[];

  // Go through the input one line at a time.
  for (final line in lines) {
    // Remove surrounding whitespace (spaces, \r from Windows line endings).
    final row = line.trim();

    // A blank line ends the current region.
    if (row.isEmpty) {
      // Keep the region if it has any rows (two blank lines in a row are fine).
      if (current.isNotEmpty) regions.add(current);

      // Start a fresh region.
      current = [];
    } else {
      // Otherwise this row belongs to the current region.
      current.add(row);
    }
  }

  // The last region has no blank line after it, so add it here.
  if (current.isNotEmpty) regions.add(current);

  // All the regions, in order.
  return regions;
}

/// The fewest instructions needed to put every robot in [region] into its own
/// shelter.
///
/// Robots can get in each other's way, but that never costs extra moves:
/// if robot A is blocked by robot B, they can swap jobs (B carries on along
/// A's route, and A takes over B's), and the total distance stays the same.
/// So the answer is the cheapest way to pair up robots with shelters, where
/// each pair costs the shortest walking distance between them.
int fewestInstructions(List<String> region) {
  // Every robot's starting tile.
  final robots = <Tile>[];

  // Every shelter's tile.
  final shelters = <Tile>[];

  // Look at every tile in the region.
  for (var row = 0; row < region.length; row++) {
    // Every column of this row.
    for (var col = 0; col < region[row].length; col++) {
      // What's on this tile.
      final char = region[row][col];

      // Note robots and shelters.
      if (char == '@') robots.add((row, col));
      if (char == 'S') shelters.add((row, col));

      // Anything other than the four known tiles means the input is wrong.
      if (!'.#@S'.contains(char)) throw FormatException('Unknown tile "$char" in region.');
    }
  }

  // Every robot needs its own shelter.
  if (shelters.length < robots.length) {
    // Not enough shelters: there's no answer.
    throw StateError('${robots.length} robots but only ${shelters.length} shelters.');
  }

  // For each robot, the walking distance to each shelter (null = can't reach).
  final distances = [
    // One search per robot finds its distance to every tile...
    for (final steps in robots.map((robot) => walkingDistances(region, robot)))
      // ...then look up each shelter in it.
      [for (final shelter in shelters) steps[shelter]],
  ];

  // Find the cheapest way to give every robot a different shelter.
  return cheapestPairing(distances);
}

/// Breadth-first search: how many steps it takes to walk from [start] to every
/// tile it can reach, without stepping on crystals ('#').
Map<Tile, int> walkingDistances(List<String> region, Tile start) {
  // The start is 0 steps from itself.
  final steps = <Tile, int>{start: 0};

  // Tiles we've reached but haven't looked past yet, nearest first.
  final queue = Queue<Tile>.of([start]);

  // Keep going until every reachable tile has been looked at.
  while (queue.isNotEmpty) {
    // Take the nearest tile we haven't looked past yet.
    final tile = queue.removeFirst();
    final (row, col) = tile;

    // Try moving up, down, left and right.
    for (final (r, c) in [(row - 1, col), (row + 1, col), (row, col - 1), (row, col + 1)]) {
      // Skip anything off the map.
      if (r < 0 || r >= region.length || c < 0 || c >= region[r].length) continue;

      // Robots never step on crystals.
      if (region[r][c] == '#') continue;

      // Skip tiles we've already reached by a route at least as short.
      if (steps.containsKey((r, c))) continue;

      // One step further than the tile we came from.
      steps[(r, c)] = steps[tile]! + 1;

      // Look past this tile later, after the nearer ones.
      queue.add((r, c));
    }
  }

  // Steps to every reachable tile.
  return steps;
}

/// Given costs[robot][shelter] (null = impossible), returns the smallest total
/// cost of giving every robot a different shelter.
///
/// This is the "assignment problem", solved with the Hungarian algorithm.
/// Trying every possible pairing would take far too long (10 robots already
/// have 3.6 million orders), while this takes roughly robots² × shelters steps.
///
/// The idea: give every robot and shelter a "price" so that, after
/// subtracting prices, some pairs cost exactly 0. Add robots one at a time,
/// always pairing along 0-cost links; when stuck, adjust the prices by the
/// smallest amount that creates a new 0-cost link, and try again.
int cheapestPairing(List<List<int?>> costs) {
  // How many robots (rows) and shelters (columns) there are.
  final robots = costs.length;
  final shelters = robots == 0 ? 0 : costs.first.length;

  // No robots means nothing to move.
  if (robots == 0) return 0;

  // A cost so large it means "impossible", but still safe to add up.
  const impossible = 1 << 40;

  // The cost of pairing robot i with shelter j, counting from 1 (the
  // algorithm uses row and column 0 as a "nobody yet" placeholder).
  int cost(int i, int j) => costs[i - 1][j - 1] ?? impossible;

  // The price of each robot (index 1..robots) and shelter (index 0..shelters).
  final robotPrice = List.filled(robots + 1, 0);
  final shelterPrice = List.filled(shelters + 1, 0);

  // owner[j] = which robot currently has shelter j (0 = nobody).
  final owner = List.filled(shelters + 1, 0);

  // For retracing the path that adds each new robot: the shelter we came from.
  final cameFrom = List.filled(shelters + 1, 0);

  // Add robots one at a time.
  for (var robot = 1; robot <= robots; robot++) {
    // Start the search from the placeholder shelter 0, "owned" by the new robot.
    owner[0] = robot;
    var shelter = 0;

    // The cheapest price-adjusted cost found so far to reach each shelter.
    final cheapest = List.filled(shelters + 1, impossible * 2);

    // Which shelters are already part of this search.
    final used = List.filled(shelters + 1, false);

    // Grow the search until it reaches a shelter that nobody owns.
    do {
      // Add the current shelter to the search.
      used[shelter] = true;

      // The robot that owns it, whose options we look at next.
      final current = owner[shelter];

      // The smallest price change that lets the search reach a new shelter.
      var delta = impossible * 2;

      // The shelter that price change reaches.
      var next = 0;

      // Check every shelter not yet in the search.
      for (var j = 1; j <= shelters; j++) {
        // Skip shelters already in the search.
        if (used[j]) continue;

        // The price-adjusted cost of reaching shelter j through this robot.
        final adjusted = cost(current, j) - robotPrice[current] - shelterPrice[j];

        // If that's a cheaper way to reach shelter j, remember it.
        if (adjusted < cheapest[j]) {
          // Store the cheaper cost...
          cheapest[j] = adjusted;

          // ...and where we came from to get it.
          cameFrom[j] = shelter;
        }

        // Track the cheapest shelter overall.
        if (cheapest[j] < delta) {
          // The new smallest price change...
          delta = cheapest[j];

          // ...and the shelter it reaches.
          next = j;
        }
      }

      // Adjust prices by delta, so that `next` becomes reachable at cost 0.
      for (var j = 0; j <= shelters; j++) {
        // Shelters in the search, and their owners, shift together...
        if (used[j]) {
          // ...the owner gets more expensive...
          robotPrice[owner[j]] += delta;

          // ...and the shelter gets cheaper by the same amount.
          shelterPrice[j] -= delta;
        } else {
          // Shelters outside the search are now delta closer.
          cheapest[j] -= delta;
        }
      }

      // Move the search to the newly reachable shelter.
      shelter = next;

      // Stop once we reach a shelter that nobody owns yet.
    } while (owner[shelter] != 0);

    // Walk back along the search path, shifting each shelter to the robot
    // that reached it. This frees up the first one for the new robot.
    do {
      // The shelter we reached this one from.
      final previous = cameFrom[shelter];

      // Its owner takes this shelter instead.
      owner[shelter] = owner[previous];

      // Step back along the path.
      shelter = previous;

      // Stop when we're back at the placeholder.
    } while (shelter != 0);
  }

  // Add up the real costs of the final pairing.
  var total = 0;

  // Every shelter...
  for (var j = 1; j <= shelters; j++) {
    // ...that has an owner adds the cost of that pairing.
    if (owner[j] != 0) total += cost(owner[j], j);
  }

  // If the best pairing still needed an "impossible" pair, there's no answer.
  if (total >= impossible) {
    // Stop with a clear error.
    throw StateError('Some robot cannot reach a shelter of its own.');
  }

  // The cheapest total number of steps.
  return total;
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
