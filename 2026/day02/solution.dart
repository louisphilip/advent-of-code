// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// The waypoint colors in the order they repeat along the track:
/// red, orange, yellow, green, blue, violet.
const colors = 'roygbv';

/// Day 2: Fulminating Farmland.
///
/// Takes the robot's program (a string of color letters), starts the robot on
/// a red waypoint, and returns the total distance it travels.
int solve(String program) {
  // Where the robot is in the color cycle: 0 = red, 1 = orange, ... 5 = violet.
  var position = 0;

  // The running total of how far the robot has traveled.
  var total = 0;

  // Go through the program one letter (instruction) at a time.
  for (final instruction in program.split('')) {
    // Skip whitespace, such as the newline at the end of the input file.
    if (instruction.trim().isEmpty) continue;

    // Find where this color sits in the cycle, e.g. 'b' -> 4.
    final target = colors.indexOf(instruction);

    // indexOf returns -1 if the letter isn't one of the six colors.
    if (target == -1) {
      // Stop with a clear error instead of returning a wrong answer.
      throw FormatException('Unknown color "$instruction" in program.');
    }

    // Steps forward from our color to the target color, wrapping after violet.
    // Dart's % always gives 0..5 here, even when target - position is negative.
    var distance = (target - position) % colors.length;

    // Distance 0 means "same color": the next one is a full cycle (6) ahead.
    if (distance == 0) distance = colors.length;

    // Add this move to the running total.
    total += distance;

    // The robot is now standing on the target color.
    position = target;
  }

  // After the last instruction, report how far the robot went in total.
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

  // Read the whole file as one string, solve the puzzle and print the answer.
  print(solve(file.readAsStringSync()));
}
