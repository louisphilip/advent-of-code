// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// The item number to look up: the official North Pole hard copy of pi.
final itemNumber = BigInt.from(2026);

/// Matches one instruction, in either form, with an optional condition:
///   acc = acc + X [if acc < Y | if acc > Y]
///   acc = X - acc [if acc < Y | if acc > Y]
final instructionPattern = RegExp(
  // Start of the line, then either "acc + X" (X in group 1) or "X - acc" (group 2).
  r'^acc = (?:acc \+ (-?\d+)|(-?\d+) - acc)'
  // Optionally " if acc < Y" or " if acc > Y" (the sign in group 3, Y in group 4).
  r'(?: if acc ([<>]) (-?\d+))?$',
);

/// Day 11: Sprawling Warehouse.
///
/// Runs the logistics program on item 2026 and returns the location ID.
BigInt solve(List<String> lines) => run(lines, itemNumber);

/// Runs every instruction in [lines] from top to bottom, starting the
/// accumulator at [start], and returns the final accumulator.
///
/// BigInt (no size limit) is used because the real input has numbers in the
/// tens of trillions, and adding many of them could overflow a normal int.
BigInt run(List<String> lines, BigInt start) {
  // The accumulator, the program's only storage.
  var acc = start;

  // Go through the program one line at a time.
  for (final line in lines) {
    // Remove surrounding whitespace (spaces, \r from Windows line endings).
    final text = line.trim();

    // Skip empty lines, such as the blank line at the end of most input files.
    if (text.isEmpty) continue;

    // Split the instruction into its parts.
    final match = instructionPattern.firstMatch(text);

    // A line that doesn't fit either form means the input isn't what we expect.
    if (match == null) throw FormatException('Unrecognised instruction: "$text"');

    // The comparison, if there is one: "<", ">" or null for "always run".
    final comparison = match[3];

    // If there's a condition, check it against the accumulator as it is now.
    if (comparison != null) {
      // The number Y the accumulator is compared with.
      final limit = BigInt.parse(match[4]!);

      // "if acc < Y": skip this instruction unless acc is less than Y.
      if (comparison == '<' && !(acc < limit)) continue;

      // "if acc > Y": skip this instruction unless acc is greater than Y.
      if (comparison == '>' && !(acc > limit)) continue;
    }

    // "acc = acc + X" puts X in group 1.
    if (match[1] case final x?) {
      // Add X to the accumulator.
      acc = acc + BigInt.parse(x);
    } else {
      // "acc = X - acc" puts X in group 2: subtract the accumulator from X.
      acc = BigInt.parse(match[2]!) - acc;
    }
  }

  // After the last instruction, the accumulator holds the location ID.
  return acc;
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

  // Read every line of the file, run the program and print the location ID.
  print(solve(file.readAsLinesSync()));
}
