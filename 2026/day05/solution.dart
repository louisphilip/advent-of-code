// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// What a button does: takes the number on the screen, returns the new one.
/// BigInt (a whole number with no size limit) is used because appending digits
/// and multiplying can quickly produce numbers too big for a normal int.
typedef Button = BigInt Function(BigInt screen);

/// How many presses the puzzle allows.
const maxPresses = 3;

/// Day 5: Rhythmic Factory.
///
/// Takes the puzzle input (the list of buttons) and returns the sum of every
/// distinct number reachable from 0 in at most three presses.
BigInt solve(String input) {
  // Turn the text into buttons we can press.
  final buttons = parseButtons(input);

  // Find every number we can reach, then add them all up.
  return reachable(buttons, maxPresses).fold(BigInt.zero, (sum, n) => sum + n);
}

/// Returns every distinct number the screen can show after at most [presses]
/// presses, starting from 0.
Set<BigInt> reachable(List<Button> buttons, int presses) {
  // Every number seen so far. 0 counts: it's on screen before any press.
  final seen = <BigInt>{BigInt.zero};

  // The numbers reached with exactly the presses made so far (none yet).
  var current = <BigInt>{BigInt.zero};

  // Each pass of this loop is one more button press.
  for (var press = 0; press < presses; press++) {
    // Press every button on every number from the last round.
    // Using a set means each number is only kept once.
    current = {
      // For each number we could be looking at...
      for (final screen in current)
        // ...try pressing each button...
        for (final button in buttons)
          // ...and keep the number that appears.
          button(screen),
    };

    // Remember all of them.
    seen.addAll(current);
  }

  // Everything reachable in 0, 1, 2 or 3 presses.
  return seen;
}

/// Reads every `[...]` label in [input] and turns each into a [Button].
List<Button> parseButtons(String input) {
  // Matches one button: a '[', then any characters except ']', then ']'.
  final labelPattern = RegExp(r'\[([^\]]+)\]');

  // Find all the labels, take the text inside the brackets, and parse it.
  final buttons = labelPattern.allMatches(input).map((m) => parseButton(m[1]!)).toList();

  // With no buttons, the input is almost certainly wrong.
  if (buttons.isEmpty) {
    // Stop with a clear error.
    throw const FormatException('No buttons like [9] or [oct] found in input.');
  }

  // The full list of buttons, in the order they appear.
  return buttons;
}

/// Turns one label, such as "*9", "1->9" or "oct", into a [Button].
Button parseButton(String label) {
  // [oct]: rewrite the number in base 8, then read those digits as decimal.
  if (label == 'oct') return (n) => BigInt.parse(n.toRadixString(8));

  // [bksp]: drop the last digit. Dividing by 10 and rounding down does exactly
  // that, and a single digit becomes 0, as the puzzle requires.
  if (label == 'bksp') return (n) => n ~/ BigInt.from(10);

  // [*A]: multiply by A.
  if (label.startsWith('*')) {
    // The number after the '*'.
    final a = BigInt.parse(label.substring(1));

    // Multiply the screen by it.
    return (n) => n * a;
  }

  // [/A]: divide by A, rounding down.
  if (label.startsWith('/')) {
    // The number after the '/'.
    final a = BigInt.parse(label.substring(1));

    // Dividing by zero is impossible, so reject it while reading the input.
    if (a == BigInt.zero) throw FormatException('Cannot divide by zero: [$label]');

    // ~/ is Dart's "divide and round down" for whole numbers.
    return (n) => n ~/ a;
  }

  // [A->B]: replace every A in the number's digits with B.
  if (label.contains('->')) {
    // Split "1->9" into the part before the arrow ("1") and after it ("9").
    final [from, to] = label.split('->');

    // Swap the digits as text, then turn the text back into a number.
    // BigInt.parse drops any leading zeros the swap creates, e.g. "08" -> 8.
    return (n) => BigInt.parse(n.toString().replaceAll(from, to));
  }

  // [A]: append A's digits. Only digits are allowed here.
  if (RegExp(r'^\d+$').hasMatch(label)) {
    // A screen showing 0 is replaced by A rather than written as "0A".
    // Parsing "0" + A gives the same thing, so one rule covers both cases.
    return (n) => BigInt.parse('$n$label');
  }

  // Anything else is a button we don't know how to press.
  throw FormatException('Unknown button: [$label]');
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
