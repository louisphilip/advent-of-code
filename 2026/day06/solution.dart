// Gives us Queue, a list you can add to at the back and take from the front.
import 'dart:collection';

// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

// Gives us sqrt(), to work out how wide the grid is.
import 'dart:math';

/// Day 6: Obscured Airfield.
///
/// Takes the instruction manual (one line per light) and returns the ID of the
/// light in the exact middle of the grid.
int solve(List<String> lines) => findMiddle(parse(lines));

/// Turns the manual into a map from each light's ID to the IDs of the lights
/// it's wired to, e.g. for the example: {7: {8, 5}, 8: {7, 6, 3}, ...}.
Map<int, Set<int>> parse(List<String> lines) {
  // Light ID -> the set of light IDs it's wired to.
  final wires = <int, Set<int>>{};

  // Go through the manual one line at a time.
  for (final line in lines) {
    // Remove surrounding whitespace (spaces, \r from Windows line endings).
    final trimmed = line.trim();

    // Skip empty lines, such as the blank line at the end of most input files.
    if (trimmed.isEmpty) continue;

    // Split "5-7,6,2" at the dash into "5" and "7,6,2".
    final parts = trimmed.split('-');

    // A valid line has exactly one dash, so exactly two parts.
    if (parts.length != 2) {
      // Stop with a clear error that shows the bad line.
      throw FormatException('Expected "light-a,b,c" but got "$trimmed".');
    }

    // The light this line is about, e.g. 5.
    final light = int.parse(parts[0].trim());

    // Each light listed after the dash, e.g. "7", "6" and "2".
    for (final text in parts[1].split(',')) {
      // Turn the text into a number.
      final other = int.parse(text.trim());

      // Record the wire from this light to the other one. putIfAbsent creates
      // an empty set the first time we see a light.
      wires.putIfAbsent(light, () => {}).add(other);

      // Wires work both ways, so record it from the other end as well.
      // This also makes sure lights with no line of their own (like 4 in the
      // example) still end up in the map.
      wires.putIfAbsent(other, () => {}).add(light);
    }
  }

  // The finished map. Sets mean a wire listed twice is only stored once.
  return wires;
}

/// Returns the ID of the light exactly in the middle of the grid.
///
/// The idea: corners are the only lights with 2 neighbours, so they're easy to
/// find. In a grid n lights wide, the middle light is exactly n - 1 wires away
/// from every corner, and no other light is.
int findMiddle(Map<int, Set<int>> wires) {
  // How many lights there are in total.
  final count = wires.length;

  // A square grid n lights wide has n * n lights, so n is the square root.
  // round() turns e.g. 2.9999999 back into 3 after floating-point maths.
  final width = sqrt(count).round();

  // If the count isn't a perfect square, the lights can't form a square grid.
  if (width * width != count) {
    // Stop with a clear error instead of returning a wrong answer.
    throw FormatException('$count lights cannot form a square grid.');
  }

  // An even width (like 4 x 4) has no single middle light.
  if (width.isEven) {
    // Stop with a clear error.
    throw FormatException('A $width x $width grid has no single middle light.');
  }

  // A 1 x 1 grid is just one light, which is its own middle.
  if (width == 1) return wires.keys.single;

  // The corners: the only lights wired to exactly 2 others.
  final corners = [
    // Look at every light...
    for (final light in wires.keys)
      // ...and keep it if it has exactly 2 neighbours.
      if (wires[light]!.length == 2) light,
  ];

  // A square grid always has exactly 4 corners.
  if (corners.length != 4) {
    // Stop with a clear error.
    throw FormatException('Expected 4 corners, found ${corners.length}.');
  }

  // For each corner, how many wires away every light is from it.
  final fromCorners = [for (final corner in corners) distancesFrom(wires, corner)];

  // The lights that are exactly width - 1 wires from all four corners.
  final middles = [
    // Look at every light...
    for (final light in wires.keys)
      // ...and keep it if every corner is exactly width - 1 away.
      if (fromCorners.every((distances) => distances[light] == width - 1)) light,
  ];

  // In a real grid exactly one light qualifies.
  if (middles.length != 1) {
    // Anything else means the wiring isn't a proper grid.
    throw FormatException('Expected 1 middle light, found ${middles.length}.');
  }

  // The one and only middle light.
  return middles.single;
}

/// Breadth-first search: returns how many wires away every light is from
/// [start], e.g. {start: 0, its neighbours: 1, their neighbours: 2, ...}.
Map<int, int> distancesFrom(Map<int, Set<int>> wires, int start) {
  // The start light is 0 wires from itself.
  final distances = {start: 0};

  // Lights we've reached but haven't looked past yet, nearest first.
  final queue = Queue.of([start]);

  // Keep going until every reachable light has been looked at.
  while (queue.isNotEmpty) {
    // Take the nearest light we haven't looked past yet.
    final light = queue.removeFirst();

    // Look at every light wired to it.
    for (final neighbour in wires[light]!) {
      // Skip lights we've already reached: we found them by a route at least
      // as short, because the queue hands out lights nearest first.
      if (distances.containsKey(neighbour)) continue;

      // One wire further than the light we came from.
      distances[neighbour] = distances[light]! + 1;

      // Look past this one later, after the nearer lights.
      queue.add(neighbour);
    }
  }

  // Every light's distance from start.
  return distances;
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
