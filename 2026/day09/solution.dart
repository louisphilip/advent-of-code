// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

// =============================================================================
// Directions. Each trace connects in exactly two of these four directions.
// Each direction is one bit, so a shape is just two bits added together.
// =============================================================================

/// Connects to the tile above.
const up = 1;

/// Connects to the tile to the right.
const right = 2;

/// Connects to the tile below.
const down = 4;

/// Connects to the tile to the left.
const left = 8;

/// All four directions, with how to step to the neighbour in that direction
/// (change in row, change in column) and which direction points back.
const directions = [
  // Up: one row higher; the tile above points back down.
  (dir: up, dRow: -1, dCol: 0, back: down),
  // Right: one column further; the tile to the right points back left.
  (dir: right, dRow: 0, dCol: 1, back: left),
  // Down: one row lower; the tile below points back up.
  (dir: down, dRow: 1, dCol: 0, back: up),
  // Left: one column back; the tile to the left points back right.
  (dir: left, dRow: 0, dCol: -1, back: right),
];

// =============================================================================
// The six trace shapes.
// =============================================================================

/// Each trace shape: its symbol, which directions it connects, and its base
/// print time in microseconds.
const shapes = [
  // | connects above and below.
  (symbol: '|', connects: up | down, baseTime: 2),
  // - connects left and right.
  (symbol: '-', connects: left | right, baseTime: 3),
  // F connects below and right.
  (symbol: 'F', connects: down | right, baseTime: 5),
  // 7 connects below and left.
  (symbol: '7', connects: down | left, baseTime: 7),
  // L connects above and right.
  (symbol: 'L', connects: up | right, baseTime: 11),
  // J connects above and left.
  (symbol: 'J', connects: up | left, baseTime: 13),
];

/// "Could be any of the six shapes": one bit per shape, all six bits set.
const anyShape = (1 << 6) - 1;

/// An obstruction is stored as "no possible shapes", which also means "never
/// connects to anything", which is exactly how neighbours should treat it.
const obstruction = 0;

/// Day 9: Peaceful Parlor.
///
/// Takes the sketch of the mainboard and returns the total print time of
/// every trace whose shape is known or can be deduced.
int solve(List<String> lines) => printTime(deduce(parse(lines)));

/// Turns the sketch into a grid of "possible shapes" for each tile.
///
/// Each tile is a number whose bits say which of the six [shapes] it could
/// still be: one bit for a known trace, all six for a damaged one ('.'), and
/// none for an obstruction ('#').
List<List<int>> parse(List<String> lines) {
  // Drop surrounding whitespace and blank lines, keeping only the grid rows.
  final rows = lines.map((line) => line.trim()).where((l) => l.isNotEmpty).toList();

  // An empty sketch has nothing to solve.
  if (rows.isEmpty) throw const FormatException('The sketch is empty.');

  // Build the grid one row at a time.
  return [
    // For each row of the sketch...
    for (final row in rows)
      [
        // ...turn each character into its possible shapes.
        for (final char in row.split('')) possibilitiesFor(char, rows.first.length, row.length),
      ],
  ];
}

/// The possible shapes for one character of the sketch.
int possibilitiesFor(String char, int expectedWidth, int rowWidth) {
  // Every row must be the same width, or the grid isn't a rectangle.
  if (rowWidth != expectedWidth) {
    // Stop with a clear error.
    throw FormatException('Rows have different widths ($expectedWidth and $rowWidth).');
  }

  // An obstruction: no shapes at all.
  if (char == '#') return obstruction;

  // A damaged trace: could be any shape.
  if (char == '.') return anyShape;

  // Otherwise it should be one of the six trace symbols.
  final index = shapes.indexWhere((shape) => shape.symbol == char);

  // Anything else is a character we don't understand.
  if (index == -1) throw FormatException('Unknown tile "$char".');

  // A known trace: only its own bit is set.
  return 1 << index;
}

/// Narrows down every damaged tile as far as the rules allow, and returns
/// the updated grid.
///
/// The rule: two neighbouring tiles either both connect to each other, or
/// neither does. A tile at the edge of the board, or next to an obstruction,
/// can't connect that way at all.
///
/// We keep a to-do list of tiles to re-check. Whenever a tile loses some
/// possible shapes, its four neighbours might be affected, so they go back on
/// the list. When the list is empty, nothing more can be deduced.
List<List<int>> deduce(List<List<int>> grid) {
  // How many rows and columns the board has.
  final height = grid.length;
  final width = grid.first.length;

  // Every tile starts on the to-do list, as (row, column) pairs.
  final todo = [
    // Every row...
    for (var row = 0; row < height; row++)
      // ...and every column.
      for (var col = 0; col < width; col++) (row, col),
  ];

  // Keep going until there's nothing left to re-check.
  while (todo.isNotEmpty) {
    // Take a tile from the list.
    final (row, col) = todo.removeLast();

    // What this tile could be before we look at its neighbours.
    final before = grid[row][col];

    // Obstructions never change, so skip them.
    if (before == obstruction) continue;

    // Start from the current possibilities and rule shapes out.
    var after = before;

    // Look in each of the four directions.
    for (final (:dir, :dRow, :dCol, :back) in directions) {
      // The neighbour's position.
      final r = row + dRow;
      final c = col + dCol;

      // What the neighbour could be. Off the board counts as an obstruction.
      final neighbour = (r < 0 || r >= height || c < 0 || c >= width) ? obstruction : grid[r][c];

      // Is the neighbour an obstruction (or off the board)?
      final blocked = neighbour == obstruction;

      // Could the neighbour connect back towards us? Never if it's blocked.
      final canConnect = !blocked && anyConnects(neighbour, back);

      // Could it not connect back? Always if it's blocked.
      final canRefuse = blocked || anyRefuses(neighbour, back);

      // Keep only the shapes that agree with at least one neighbour option.
      after = keepShapes(after, (connects) {
        // Does this shape of ours connect in this direction?
        final ours = connects & dir != 0;

        // If we connect, the neighbour must be able to connect back; if we
        // don't, the neighbour must be able to not connect.
        return ours ? canConnect : canRefuse;
      });
    }

    // If every shape was ruled out, the sketch contradicts itself.
    if (after == obstruction) {
      // Stop with a clear error showing where (counting from 0).
      throw StateError('No shape fits the tile at row $row, column $col.');
    }

    // Nothing was ruled out, so the neighbours aren't affected.
    if (after == before) continue;

    // Store the narrowed-down possibilities.
    grid[row][col] = after;

    // Each neighbour might now be able to rule something out, so re-check it.
    for (final (dir: _, :dRow, :dCol, back: _) in directions) {
      // The neighbour's position.
      final r = row + dRow;
      final c = col + dCol;

      // Only neighbours that are on the board.
      if (r >= 0 && r < height && c >= 0 && c < width) todo.add((r, c));
    }
  }

  // The grid, narrowed down as far as possible.
  return grid;
}

/// True if any of the shapes in [possible] connects in direction [dir].
bool anyConnects(int possible, int dir) =>
    // Check each shape that's still possible.
    _possibleShapes(possible).any((shape) => shape.connects & dir != 0);

/// True if any of the shapes in [possible] does NOT connect in direction [dir].
bool anyRefuses(int possible, int dir) =>
    // Check each shape that's still possible.
    _possibleShapes(possible).any((shape) => shape.connects & dir == 0);

/// Keeps only the shapes in [possible] for which [test] is true.
int keepShapes(int possible, bool Function(int connects) test) {
  // Start with nothing and add back the shapes that pass.
  var kept = 0;

  // Go through all six shapes.
  for (var i = 0; i < shapes.length; i++) {
    // Keep shape i if it was possible and passes the test.
    if (possible & (1 << i) != 0 && test(shapes[i].connects)) kept |= 1 << i;
  }

  // The shapes that survived.
  return kept;
}

/// The shapes whose bits are set in [possible].
Iterable<({String symbol, int connects, int baseTime})> _possibleShapes(int possible) =>
    // Pick out shape i whenever bit i is set.
    [for (var i = 0; i < shapes.length; i++) if (possible & (1 << i) != 0) shapes[i]];

/// The shape a tile is known to be, or null if it's an obstruction or could
/// still be more than one shape.
({String symbol, int connects, int baseTime})? knownShape(int possible) {
  // The shapes still possible for this tile.
  final options = _possibleShapes(possible).toList();

  // Known only if exactly one shape is left.
  return options.length == 1 ? options.single : null;
}

/// Adds up the print time of every tile whose shape is known.
int printTime(List<List<int>> grid) {
  // The running total, in microseconds.
  var total = 0;

  // Go through every row...
  for (var row = 0; row < grid.length; row++) {
    // ...and every column.
    for (var col = 0; col < grid[row].length; col++) {
      // The tile's shape, if it's known.
      final shape = knownShape(grid[row][col]);

      // Obstructions and undecided tiles add nothing.
      if (shape == null) continue;

      // The position factor: 1, plus 1 per row down, plus 1000 per column across.
      final factor = 1 + row + 1000 * col;

      // Add this tile's print time.
      total += shape.baseTime * factor;
    }
  }

  // The total print time.
  return total;
}

/// Draws the grid like the puzzle does: known shapes as their symbol,
/// obstructions as '#', and undecided tiles as '.'.
String draw(List<List<int>> grid) => grid
    // One line per row.
    .map((row) => row
        // Each tile as one character.
        .map((possible) => possible == obstruction ? '#' : (knownShape(possible)?.symbol ?? '.'))
        // Join the row's characters together.
        .join())
    // Join the rows with line breaks.
    .join('\n');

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
