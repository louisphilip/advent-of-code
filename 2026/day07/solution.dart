// Gives us File (to read the input), stderr (to print errors) and exit().
import 'dart:io';

// Gives us max(), to line up two fractions before adding them.
import 'dart:math';

/// Day 7: Lava Flows.
///
/// Takes the location instructions and returns where SHOVEL is, as "x,y".
String solve(List<String> lines) => format(Locations.parse(lines).locate('SHOVEL'));

/// An exact number of the form numerator / 2^exponent, such as 5, 2.5 or 0.25.
///
/// "Halfway between" can create halves, and halfway between halves creates
/// quarters, and so on. Normal ints can't hold 2.5, and doubles can lose
/// precision after many halvings, so this stores the number exactly instead.
class Dyadic {
  /// The top of the fraction. BigInt has no size limit.
  final BigInt numerator;

  /// The fraction is numerator / 2^exponent; 0 means a whole number.
  final int exponent;

  /// Builds the fraction, then simplifies it, e.g. 6 / 2^2 becomes 3 / 2^1.
  factory Dyadic(BigInt numerator, int exponent) {
    // Keep dividing top and bottom by 2 while the top is still even.
    while (exponent > 0 && numerator.isEven) {
      // Halve the top...
      numerator >>= 1;
      // ...and halve the bottom.
      exponent--;
    }
    // Build the simplified fraction.
    return Dyadic._(numerator, exponent);
  }

  /// Stores the parts as given. Only used once they're already simplified.
  const Dyadic._(this.numerator, this.exponent);

  /// A whole number, such as 123.
  Dyadic.whole(int value) : this._(BigInt.from(value), 0);

  /// Adds two fractions exactly.
  Dyadic operator +(Dyadic other) {
    // Put both over the same bottom: the bigger power of 2.
    final exp = max(exponent, other.exponent);

    // Scale each top to match. `<< n` multiplies by 2^n.
    final top = (numerator << (exp - exponent)) + (other.numerator << (exp - other.exponent));

    // Build (and simplify) the sum.
    return Dyadic(top, exp);
  }

  /// Two fractions are equal if their (simplified) tops and bottoms match.
  @override
  bool operator ==(Object other) =>
      // Same type, same top, same power of 2 on the bottom.
      other is Dyadic && numerator == other.numerator && exponent == other.exponent;

  /// Equal fractions must give equal hash codes (needed whenever == changes).
  @override
  int get hashCode => Object.hash(numerator, exponent);

  /// Half of this number: the same top over a bottom twice as big.
  Dyadic half() => Dyadic(numerator, exponent + 1);

  /// Writes the number in ordinary decimal form, e.g. "10185" or "-2.75".
  @override
  String toString() {
    // Whole numbers print as they are.
    if (exponent == 0) return numerator.toString();

    // n / 2^e equals (n * 5^e) / 10^e, which is easy to write in decimal.
    final digits = (numerator.abs() * BigInt.from(5).pow(exponent)).toString()
        // Make sure there's at least one digit before the decimal point.
        .padLeft(exponent + 1, '0');

    // Where the decimal point goes: exponent digits from the right.
    final point = digits.length - exponent;

    // Put the sign, the whole part, the point and the fractional part together.
    return '${numerator.isNegative ? '-' : ''}${digits.substring(0, point)}.${digits.substring(point)}';
  }
}

/// A 2D position.
typedef Point = ({Dyadic x, Dyadic y});

/// Writes a point the way the puzzle does, e.g. "10185,13797".
String format(Point p) => '${p.x},${p.y}';

/// One instruction: how to find a location once its inputs are known.
sealed class Rule {
  /// The other locations this rule needs before it can be worked out.
  List<String> get needs;

  /// Works out the position, given the positions of everything in [needs].
  Point locate(Map<String, Point> known);
}

/// "X is at 123,456": a fixed position.
class AtRule extends Rule {
  /// The position given in the instruction.
  final Point point;

  /// Stores the position.
  AtRule(this.point);

  /// A fixed position doesn't depend on anything.
  @override
  List<String> get needs => const [];

  /// The answer is just the stored position.
  @override
  Point locate(Map<String, Point> known) => point;
}

/// "Y is -2,+8 from X": an offset from another location.
class OffsetRule extends Rule {
  /// How far to move across and down.
  final Point offset;

  /// The location to start from.
  final String from;

  /// Stores the offset and the starting location.
  OffsetRule(this.offset, this.from);

  /// We need to know where the starting location is first.
  @override
  List<String> get needs => [from];

  /// Start at `from` and move by the offset.
  @override
  Point locate(Map<String, Point> known) {
    // Where the starting location is.
    final start = known[from]!;

    // Add the offset to each coordinate.
    return (x: start.x + offset.x, y: start.y + offset.y);
  }
}

/// "Z is between X and Y": exactly halfway between two locations.
class BetweenRule extends Rule {
  /// The first end.
  final String a;

  /// The second end.
  final String b;

  /// Stores the two ends.
  BetweenRule(this.a, this.b);

  /// We need to know where both ends are first.
  @override
  List<String> get needs => [a, b];

  /// The midpoint: add the two positions and halve.
  @override
  Point locate(Map<String, Point> known) {
    // Where the first end is.
    final p = known[a]!;

    // Where the second end is.
    final q = known[b]!;

    // Halfway in each direction.
    return (x: (p.x + q.x).half(), y: (p.y + q.y).half());
  }
}

/// One instruction from the input: the location it describes, and how.
typedef Instruction = ({String name, Rule rule});

/// Every instruction from the input, plus the positions worked out from them.
///
/// A location can be described by several instructions. Some of them lead
/// nowhere (they need a location that's never defined, or go round in a
/// circle). A location is found as soon as any one of them can be worked out.
class Locations {
  /// Every instruction, in the order it appeared.
  final List<Instruction> instructions;

  /// Location name -> its position, filled in by [_workOutEverything].
  final Map<String, Point> known = {};

  /// Whether [_workOutEverything] has run yet.
  bool _done = false;

  /// Stores the instructions.
  Locations(this.instructions);

  /// Reads every instruction line.
  factory Locations.parse(List<String> lines) {
    // A signed whole number, such as 123, -2, +8 or -0.
    const n = r'([+-]?\d+)';

    // "X is at 123,456"
    final at = RegExp('^([A-Z]+) is at $n,$n\$');

    // "Y is -2,+8 from X"
    final offset = RegExp('^([A-Z]+) is $n,$n from ([A-Z]+)\$');

    // "Z is between X and Y"
    final between = RegExp(r'^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$');

    // Turns two matched number strings into a point. int.parse accepts "+8".
    Point point(String x, String y) => (x: Dyadic.whole(int.parse(x)), y: Dyadic.whole(int.parse(y)));

    // The instructions, built up as we read.
    final instructions = <Instruction>[];

    // Go through the input one line at a time.
    for (final line in lines) {
      // Remove surrounding whitespace (spaces, \r from Windows line endings).
      final text = line.trim();

      // Skip empty lines, such as the blank line at the end of most input files.
      if (text.isEmpty) continue;

      // Try each of the three instruction shapes in turn.
      if (at.firstMatch(text) case final m?) {
        // "X is at x,y"
        instructions.add((name: m[1]!, rule: AtRule(point(m[2]!, m[3]!))));
      } else if (offset.firstMatch(text) case final m?) {
        // "Y is dx,dy from X"
        instructions.add((name: m[1]!, rule: OffsetRule(point(m[2]!, m[3]!), m[4]!)));
      } else if (between.firstMatch(text) case final m?) {
        // "Z is between X and Y"
        instructions.add((name: m[1]!, rule: BetweenRule(m[2]!, m[3]!)));
      } else {
        // None of the shapes fit: stop with a clear error.
        throw FormatException('Unrecognised instruction: "$text"');
      }
    }

    // All the instructions, ready to use.
    return Locations(instructions);
  }

  /// Returns where [target] is.
  Point locate(String target) {
    // Work out every location we can (only the first time we're asked).
    if (!_done) _workOutEverything();

    // Return the answer, or explain why there isn't one.
    return known[target] ??
        (throw StateError('"$target" cannot be located: every instruction for it '
            'needs a location that is never defined, or goes round in a circle.'));
  }

  /// Works forwards from the fixed positions, filling in [known] with every
  /// location that any instruction can pin down.
  ///
  /// Each instruction waits until all the locations it needs are known, then
  /// runs once. This never loops forever: an instruction stuck behind an
  /// undefined location or a circle simply never runs.
  void _workOutEverything() {
    // Location name -> the instructions that are waiting for it.
    final waitingFor = <String, List<Instruction>>{};

    // Instruction -> how many of the locations it needs are still unknown.
    // Identity map, because two instructions can look exactly alike.
    final unknownCount = Map<Instruction, int>.identity();

    // Instructions whose inputs are all known, ready to run.
    final ready = <Instruction>[];

    // Sort every instruction into "ready now" or "waiting".
    for (final instruction in instructions) {
      // The distinct locations it needs ("between X and X" needs X once).
      final needs = instruction.rule.needs.toSet();

      // Remember how many are still unknown (none are known yet).
      unknownCount[instruction] = needs.length;

      // A fixed position needs nothing, so it can run straight away.
      if (needs.isEmpty) ready.add(instruction);

      // Otherwise, sign it up to hear about each location it needs.
      for (final need in needs) {
        // Add it to that location's waiting list.
        waitingFor.putIfAbsent(need, () => []).add(instruction);
      }
    }

    // Keep going while there's an instruction ready to run.
    while (ready.isNotEmpty) {
      // Take any ready instruction.
      final (:name, :rule) = ready.removeLast();

      // Work out the position it describes.
      final position = rule.locate(known);

      // If this location was already found another way...
      if (known[name] case final earlier?) {
        // ...both descriptions must agree.
        if (earlier != position) {
          // They don't, so there's no single right answer: stop and say so.
          throw StateError('"$name" is described as both ${format(earlier)} and ${format(position)}.');
        }

        // They agree, so nothing new was learned.
        continue;
      }

      // A newly found location: remember where it is.
      known[name] = position;

      // Tell every instruction that was waiting for this location.
      for (final waiting in waitingFor[name] ?? const <Instruction>[]) {
        // One fewer unknown input for that instruction.
        final left = unknownCount[waiting]! - 1;

        // Store the new count.
        unknownCount[waiting] = left;

        // If that was its last unknown input, it can run now.
        if (left == 0) ready.add(waiting);
      }
    }

    // Don't do all this again for the next question.
    _done = true;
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

  // Read every line of the file, solve the puzzle and print the answer.
  print(solve(file.readAsLinesSync()));
}
