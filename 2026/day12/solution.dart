// Gives us SplayTreeSet, a sorted set we use as a priority queue.
import 'dart:collection';

// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

// =============================================================================
// Doors. Every room has one door in the middle of each of its four sides.
// =============================================================================

/// The four doors, numbered so that (door + 2) % 4 is the opposite door.
const up = 0, right = 1, down = 2, left = 3;

/// Door names, for error messages.
const doorNames = ['up', 'right', 'down', 'left'];

/// The door directly facing [door] in the neighbouring room.
int opposite(int door) => (door + 2) % 4;

/// How to step through each door: (change in row, change in column).
const steps = [(-1, 0), (0, 1), (1, 0), (0, -1)];

/// One room type from the input.
class Room {
  /// The room's single-character name.
  final String name;

  /// Recursive mode: a square grid of room names.
  final List<String> recursive;

  /// Mundane mode: a square grid of walls ('#') and floor ('.').
  final List<String> mundane;

  /// Stores the three parts.
  Room(this.name, this.recursive, this.mundane);
}

/// Door-to-door walking distances for every room at one level:
/// distances[name][from][to], or null if those two doors aren't connected.
typedef Distances = Map<String, List<List<int?>>>;

/// Day 12: Unfathomable Workshop.
///
/// Returns the fewest steps across the workshop: room T in recursive mode,
/// expanded [expansions] times, then every room deployed in mundane mode.
int solve(String input, {int expansions = 8}) {
  // Read every room from the input.
  final rooms = parse(input);

  // Level 0: the distances inside each mundane room.
  var distances = mundaneDistances(rooms);

  // T in recursive mode is a grid of rooms, and every expansion adds another
  // level, so the workshop as a whole is T at level expansions + 1.
  for (var level = 1; level <= expansions + 1; level++) {
    // Make sure only the middle doors matter at this level (see the function).
    checkOnlyMiddleDoorsMatter(rooms, distances);

    // Work out every room's distances at this level from the level below.
    distances = nextLevel(rooms, distances);
  }

  // The workshop's left and right doors are the only edge cells that lead
  // anywhere, so the answer is the distance between them.
  final across = distances['T']![left][right];

  // If they aren't connected, there's no way across.
  if (across == null) throw StateError('There is no way across the workshop.');

  // The fewest steps from the left edge to the right edge.
  return across;
}

/// Reads every `Room "X":` block: a recursive grid, a blank line, then a
/// mundane grid.
Map<String, Room> parse(String input) {
  // Matches a room header and captures the room's name.
  final header = RegExp(r'^Room "(.)":[ \t]*\r?$', multiLine: true);

  // Every header in the input, in order.
  final headers = header.allMatches(input).toList();

  // No headers means the input isn't what we expect.
  if (headers.isEmpty) throw const FormatException('No "Room" headers found.');

  // Name -> room, built up as we read.
  final rooms = <String, Room>{};

  // Go through the headers one at a time.
  for (var i = 0; i < headers.length; i++) {
    // The room's name, from the header.
    final name = headers[i][1]!;

    // The text between this header and the next (or the end of the input).
    final body = input.substring(headers[i].end, i + 1 < headers.length ? headers[i + 1].start : input.length);

    // Split it into grids at blank lines, and each grid into trimmed rows.
    final grids = body
        // A blank line (possibly with spaces or \r) separates grids.
        .split(RegExp(r'\n[ \t\r]*\n'))
        // Turn each grid into its non-empty, trimmed rows.
        .map((grid) => grid.split('\n').map((row) => row.trim()).where((row) => row.isNotEmpty).toList())
        // Ignore empty pieces left by extra blank lines.
        .where((grid) => grid.isNotEmpty)
        .toList();

    // Each room should have exactly a recursive grid and a mundane grid.
    if (grids.length != 2) throw FormatException('Room "$name" should have 2 grids, found ${grids.length}.');

    // Names are case-sensitive and must be unique.
    if (rooms.containsKey(name)) throw FormatException('Room "$name" is defined twice.');

    // Store it.
    rooms[name] = Room(name, grids[0], grids[1]);
  }

  // Check every room is the same odd size, with known names and doors.
  validate(rooms);

  // All the rooms, ready to use.
  return rooms;
}

/// Checks the rooms fit the puzzle's rules, so nothing is silently misread.
void validate(Map<String, Room> rooms) {
  // There must be a room T to start from.
  if (!rooms.containsKey('T')) throw const FormatException('There is no room "T".');

  // Every grid must be the same size as T's.
  final size = rooms['T']!.mundane.length;

  // Doors sit in the exact middle of each side, so the size must be odd.
  if (size.isEven) throw FormatException('Rooms are $size wide, so they have no middle.');

  // The middle row/column, where every door is.
  final middle = size ~/ 2;

  // Check each room.
  for (final room in rooms.values) {
    // Both grids must be size x size.
    for (final grid in [room.recursive, room.mundane]) {
      // Right number of rows, each of the right length.
      if (grid.length != size || grid.any((row) => row.length != size)) {
        // Stop with a clear error.
        throw FormatException('Room "${room.name}" has a grid that isn\'t $size x $size.');
      }
    }

    // Every name in the recursive grid must be a room we know.
    for (final char in room.recursive.join().split('')) {
      // Unknown names can't be expanded.
      if (!rooms.containsKey(char)) throw FormatException('Room "${room.name}" uses unknown room "$char".');
    }

    // The mundane grid uses only walls and floor.
    if (!RegExp(r'^[#.]+$').hasMatch(room.mundane.join())) {
      // Stop with a clear error.
      throw FormatException('Room "${room.name}" has characters other than # and . in mundane mode.');
    }

    // Each side has exactly one opening, in the middle.
    for (var i = 0; i < size; i++) {
      // The four edge cells at position i: top, bottom, left and right sides.
      final edges = [room.mundane[0][i], room.mundane[size - 1][i], room.mundane[i][0], room.mundane[i][size - 1]];

      // In the middle they must all be open; everywhere else, walls.
      if (edges.any((cell) => (cell == '.') != (i == middle))) {
        // Stop with a clear error.
        throw FormatException('Room "${room.name}" has an opening somewhere other than the middle of a side.');
      }
    }
  }
}

/// Level 0: for each mundane room, the walking distance between each pair of
/// doors, found with a breadth-first search from each door.
Distances mundaneDistances(Map<String, Room> rooms) => {
      // For every room...
      for (final room in rooms.values)
        room.name: [
          // ...search from each door...
          for (final from in doorCells(room.mundane.length).map((start) => walk(room.mundane, start)))
            // ...and read off the distance to each door (null if unreachable).
            [for (final to in doorCells(room.mundane.length)) from[to]],
        ],
    };

/// The (row, column) of each door cell in a size x size grid, in door order.
List<(int, int)> doorCells(int size) {
  // The middle row/column.
  final m = size ~/ 2;

  // Up, right, down, left.
  return [(0, m), (m, size - 1), (size - 1, m), (m, 0)];
}

/// Breadth-first search over floor cells: steps from [start] to every
/// reachable cell.
Map<(int, int), int> walk(List<String> grid, (int, int) start) {
  // The start is 0 steps from itself.
  final distance = {start: 0};

  // Cells reached but not looked past yet, nearest first.
  final queue = Queue.of([start]);

  // Keep going until every reachable cell has been looked at.
  while (queue.isNotEmpty) {
    // The nearest cell not looked past yet.
    final cell = queue.removeFirst();
    final (row, col) = cell;

    // Try each of the four directions.
    for (final (dRow, dCol) in steps) {
      // The neighbouring cell.
      final next = (row + dRow, col + dCol);
      final (r, c) = next;

      // Stay inside the grid, on floor, and skip cells already reached.
      if (r < 0 || r >= grid.length || c < 0 || c >= grid.length || grid[r][c] != '.') continue;
      if (distance.containsKey(next)) continue;

      // One step further than the cell we came from.
      distance[next] = distance[cell]! + 1;

      // Look past it later.
      queue.add(next);
    }
  }

  // Steps to every reachable cell.
  return distance;
}

/// Works out every room's door-to-door distances one level up.
///
/// At the next level, a room is its recursive grid of child rooms, each of
/// which behaves like a single tile with known door-to-door distances.
/// Its doors are the outward doors of the middle child on each side. The
/// fewest steps between two of them is a shortest-path search over
/// "(child, door)" points:
///   * inside a child, door to door, costs that child's distance,
///   * stepping from a child's door into the facing door of its neighbour
///     costs 1 step.
Distances nextLevel(Map<String, Room> rooms, Distances below) => {
      // For every room...
      for (final room in rooms.values)
        room.name: [
          // ...from each of its doors...
          for (var from = 0; from < 4; from++)
            // ...find the distance to each of its doors.
            shortestFrom(room.recursive, below, from),
        ],
    };

/// Shortest distances from the room's [from] door to each of its four doors,
/// moving through the child rooms in [grid] (null where unreachable).
List<int?> shortestFrom(List<String> grid, Distances below, int from) {
  // The grid's size and middle.
  final size = grid.length;
  final m = size ~/ 2;

  // The child room on the middle of each side, in door order.
  final middleChild = [(0, m), (m, size - 1), (size - 1, m), (m, 0)];

  // A point is (row, column, door), packed into one number for speed.
  int point(int row, int col, int door) => (row * size + col) * 4 + door;

  // Shortest distance found so far to each point.
  final best = <int, int>{};

  // Points to explore, cheapest first: (distance, point), sorted by distance.
  final queue = SplayTreeSet<(int, int)>((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);

  // We start standing in the [from] door of the middle child on that side.
  final (startRow, startCol) = middleChild[from];
  final start = point(startRow, startCol, from);
  best[start] = 0;
  queue.add((0, start));

  // Dijkstra's algorithm: always expand the cheapest point not yet finished.
  while (queue.isNotEmpty) {
    // The cheapest point waiting.
    final (distance, current) = queue.first;
    queue.remove(queue.first);

    // Skip it if a cheaper route was found after it was queued.
    if (distance > best[current]!) continue;

    // Unpack the point.
    final door = current % 4;
    final row = current ~/ 4 ~/ size;
    final col = current ~/ 4 % size;

    // The child room at this position, and its distances.
    final child = below[grid[row][col]]!;

    // Tries to reach [next] with a total of [cost]; keeps it if it's better.
    void relax(int next, int cost) {
      // Only if it beats what we already have.
      if (cost < (best[next] ?? cost + 1)) {
        // Remember the better distance...
        best[next] = cost;

        // ...and explore it later.
        queue.add((cost, next));
      }
    }

    // Walk across this child to each of its other doors it connects to.
    for (var other = 0; other < 4; other++) {
      // How far that is inside the child (null if not connected).
      final inside = child[door][other];

      // Move to that door if it's connected.
      if (other != door && inside != null) relax(point(row, col, other), distance + inside);
    }

    // Step through this door into the neighbouring child, if there is one.
    final (dRow, dCol) = steps[door];
    final (r, c) = (row + dRow, col + dCol);

    // One step, into the facing door of the neighbour.
    if (r >= 0 && r < size && c >= 0 && c < size) relax(point(r, c, opposite(door)), distance + 1);
  }

  // Read off the distance to each of the room's own doors.
  return [
    // For each door...
    for (var to = 0; to < 4; to++)
      // ...look up the outward door of the middle child on that side.
      best[point(middleChild[to].$1, middleChild[to].$2, to)],
  ];
}

/// Checks the key assumption: inside each room's recursive grid, the only
/// edge doors that lead to any other edge door are the four middle ones.
///
/// If that's true at every level, then a room at any level behaves like a
/// single tile with four doors, which is what [nextLevel] relies on. Other
/// edge doors only lead into dead ends, so a path along the workshop's left
/// edge can't use them either. If it's ever false, we stop instead of giving
/// a wrong answer.
void checkOnlyMiddleDoorsMatter(Map<String, Room> rooms, Distances below) {
  // Check every room.
  for (final room in rooms.values) {
    // The grid's size and middle.
    final grid = room.recursive;
    final size = grid.length;
    final m = size ~/ 2;

    // Every outward-facing door on the edge: (row, column, door).
    final edgeDoors = [
      // Every position along a side...
      for (var i = 0; i < size; i++) ...[
        // ...on the top, right, bottom and left edges.
        (0, i, up), (i, size - 1, right), (size - 1, i, down), (i, 0, left),
      ],
    ];

    // From each edge door, see which other edge doors can be reached.
    for (final (row, col, door) in edgeDoors) {
      // Is this one of the four middle doors?
      final isMiddle = (row == m || col == m);

      // Everything reachable from here, ignoring distances.
      final reached = <(int, int, int)>{(row, col, door)};
      final stack = [(row, col, door)];

      // Explore until nothing new is found.
      while (stack.isNotEmpty) {
        // The next point to look past.
        final (r, c, d) = stack.removeLast();

        // The child room here.
        final child = below[grid[r][c]]!;

        // Inside the child: every door connected to this one...
        for (var other = 0; other < 4; other++) {
          // ...if connected and new, explore it.
          if (other != d && child[d][other] != null && reached.add((r, c, other))) stack.add((r, c, other));
        }

        // Through this door into the neighbour, if there is one.
        final (dRow, dCol) = steps[d];
        final (nr, nc) = (r + dRow, c + dCol);

        // Explore the neighbour's facing door if it's on the grid and new.
        if (nr >= 0 && nr < size && nc >= 0 && nc < size && reached.add((nr, nc, opposite(d)))) {
          // Add it to the to-do stack.
          stack.add((nr, nc, opposite(d)));
        }
      }

      // Every other edge door this one reaches.
      final linked = edgeDoors.where((e) => e != (row, col, door) && reached.contains(e));

      // A non-middle door must reach none; a middle door may only reach middle ones.
      if (linked.any((e) => !isMiddle || !(e.$1 == m || e.$2 == m))) {
        // The shortcut this solution relies on doesn't hold, so stop.
        throw StateError('In room "${room.name}", the ${doorNames[door]} edge door at '
            '($row, $col) connects to another edge door that isn\'t in the middle.');
      }
    }
  }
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

  // Read the whole file, solve the puzzle and print the answer.
  print(solve(file.readAsStringSync()));
}
