// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

/// Day 8: Word Pass.
///
/// Takes the puzzle input (seed, password start, password length) and returns
/// the password.
String solve(String input) {
  // Pull the three settings out of the text.
  final (:seed, :start, :length) = parse(input);

  // Look up each letter of the password, one position at a time.
  return [
    // Password letters are at start, start + 1, ... (counting from 1).
    for (var i = BigInt.zero; i < length; i += BigInt.one)
      // Convert to counting from 0, then find the letter there.
      letterAt(seed, start - BigInt.one + i),
  ].join();
}

/// Reads "Seed: ...", "Password start: ..." and "Password length: ..." lines.
///
/// The numbers use BigInt (no size limit), in case the real input asks for a
/// letter further along than a normal int can count.
({String seed, BigInt start, BigInt length}) parse(String input) {
  // Finds "Seed: abcde" and captures the letters.
  final seed = RegExp(r'Seed:\s*(\S+)').firstMatch(input)?[1];

  // Finds "Password start: 60" and captures the number.
  final start = RegExp(r'Password start:\s*(\d+)').firstMatch(input)?[1];

  // Finds "Password length: 8" and captures the number.
  final length = RegExp(r'Password length:\s*(\d+)').firstMatch(input)?[1];

  // If any of the three is missing, the input isn't what we expect.
  if (seed == null || start == null || length == null) {
    // Stop with a clear error.
    throw const FormatException('Expected "Seed:", "Password start:" and "Password length:" lines.');
  }

  // "60th letter" counts from 1, so 0 isn't a valid start.
  if (BigInt.parse(start) < BigInt.one) {
    // Stop with a clear error.
    throw const FormatException('Password start must be 1 or more.');
  }

  // Hand back the three settings as numbers and text.
  return (seed: seed, start: BigInt.parse(start), length: BigInt.parse(length));
}

/// Returns the letter at [position] (counting from 0) of the extended string,
/// without building the string.
///
/// Every letter past the seed is a copy of an earlier letter. So we keep
/// asking "which earlier position was this copied from?" until we land inside
/// the seed, where we can just read the letter.
String letterAt(String seed, BigInt position) {
  // The seed's length, as a BigInt so it can be compared with position.
  final seedLength = BigInt.from(seed.length);

  // Keep stepping back until the position is inside the seed.
  while (position >= seedLength) {
    // Swap this position for the earlier one it was copied from.
    position = copiedFrom(seedLength, position);
  }

  // Inside the seed: read the letter directly.
  return seed[position.toInt()];
}

/// For a [position] (counting from 0) past the seed, returns the earlier
/// position its letter was copied from.
///
/// After step n the string is seedLength + (1 + 2 + ... + n) letters long,
/// which is seedLength + n(n + 1)/2. So we can work out which step added this
/// position, and where in that step's reversed copy it sits.
BigInt copiedFrom(BigInt seedLength, BigInt position) {
  // How far past the end of the seed this position is (0 = first added letter).
  final past = position - seedLength;

  // Find the step n that added it: the first n where 1 + 2 + ... + n > past.
  // n(n + 1)/2 > past means n is roughly the square root of 2 * past.
  var n = squareRoot(past * BigInt.two);

  // The guess may be a little low: move up until step n reaches past `past`.
  while (triangle(n) <= past) {
    // Not far enough yet, so it's a later step.
    n += BigInt.one;
  }

  // The guess may be a little high: move down while step n - 1 already did.
  while (n > BigInt.one && triangle(n - BigInt.one) > past) {
    // An earlier step was already long enough.
    n -= BigInt.one;
  }

  // Which letter of step n's copy this is (0 = the first letter added).
  final k = past - triangle(n - BigInt.one);

  // Step n copied the n letters starting at the nth letter, so positions
  // n - 1 to 2n - 2 when counting from 0, then wrote them in reverse order.
  // So the kth letter added came from position (2n - 2) - k.
  final source = n * BigInt.two - BigInt.two - k;

  // The string's length before step n, i.e. what step n could copy from.
  final lengthBefore = seedLength + triangle(n - BigInt.one);

  // A very short seed can make a step ask for letters that don't exist yet.
  if (n * BigInt.two - BigInt.one > lengthBefore) {
    // The puzzle's rules can't be followed, so stop and say so.
    throw StateError('Step $n needs ${n * BigInt.two - BigInt.one} letters but the '
        'string only has $lengthBefore. The seed is too short.');
  }

  // The earlier position this letter was copied from.
  return source;
}

/// 1 + 2 + ... + n, which equals n(n + 1)/2 (a "triangle number").
BigInt triangle(BigInt n) => n * (n + BigInt.one) ~/ BigInt.two;

/// The whole-number square root of [value], rounded down, e.g. 10 -> 3.
///
/// BigInt has no built-in square root, so this uses Newton's method: start
/// with a guess that's too big and keep averaging it with value / guess.
BigInt squareRoot(BigInt value) {
  // The square roots of 0 and 1 are themselves.
  if (value < BigInt.two) return value;

  // A starting guess that's definitely too big: a power of 2 with about half
  // as many binary digits as the value.
  var guess = BigInt.one << ((value.bitLength + 1) ~/ 2);

  // Each round moves the guess closer to the true square root.
  while (true) {
    // The average of the guess and value / guess.
    final next = (guess + value ~/ guess) >> 1;

    // Once the guess stops shrinking, it's the answer.
    if (next >= guess) return guess;

    // Otherwise keep the better guess and go again.
    guess = next;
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

  // Read the whole file as one string, solve the puzzle and print the answer.
  print(solve(file.readAsStringSync()));
}
