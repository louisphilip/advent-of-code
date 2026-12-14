// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// Day 4: Perilous Pier.
///
/// Takes the list of barcodes (one per line) and returns the total number of
/// printer instructions needed to reprint all of them.
int solve(List<String> lines) {
  // The running total of instructions across every barcode.
  var total = 0;

  // Go through the list one line at a time.
  for (final line in lines) {
    // Remove surrounding whitespace (spaces, \r from Windows line endings).
    final barcode = line.trim();

    // Skip empty lines, such as the blank line at the end of most input files.
    if (barcode.isEmpty) continue;

    // A valid barcode holds only the six colors and '?' for unreadable ones.
    if (!RegExp(r'^[roygbv?]+$').hasMatch(barcode)) {
      // Stop with a clear error that shows the bad barcode.
      throw FormatException('Unexpected character in barcode "$barcode".');
    }

    // Add the fewest instructions this barcode needs.
    total += shortestPattern(barcode);
  }

  // The answer is the sum over all barcodes.
  return total;
}

/// Returns the length of the shortest instruction list that, repeated over and
/// over, reproduces every readable color in [barcode].
int shortestPattern(String barcode) {
  // Try pattern lengths from shortest to longest; the first that works wins.
  for (var length = 1; length <= barcode.length; length++) {
    // Stop at the first length whose repeats agree with every known color.
    if (fits(barcode, length)) return length;
  }

  // Never reached: a pattern as long as the barcode (just copy it) always fits.
  return barcode.length;
}

/// True if repeating some instruction list of [length] colors could print
/// [barcode], treating '?' as "any color is fine here".
bool fits(String barcode, int length) {
  // One entry per instruction in the pattern, holding the color it must print.
  // null means "no known color has needed this instruction yet".
  final pattern = List<String?>.filled(length, null);

  // Walk along the barcode, one position at a time.
  for (var i = 0; i < barcode.length; i++) {
    // The color we can see at this position, or '?' if it's unreadable.
    final color = barcode[i];

    // An unreadable position can be anything, so it never breaks the pattern.
    if (color == '?') continue;

    // Which instruction prints this position: the pattern repeats every
    // `length` positions, so it's the remainder after dividing by `length`.
    final slot = i % length;

    // The first time we see a known color for this slot, it decides the slot.
    if (pattern[slot] == null) {
      // Record the color this slot must print from now on.
      pattern[slot] = color;
    } else if (pattern[slot] != color) {
      // This slot was already set to a different color, so this length fails.
      return false;
    }
  }

  // Every known color matched its slot, so this length works.
  return true;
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
