# Day 2 guide: Fulminating Farmland

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

Waypoints repeat in the colors `roygbv` forever. A robot starts on red. For
each letter in its program, it moves forward to the very next waypoint of
that color. Find the total distance it travels.

## Things to think about

**Do you need the track?**

- The track is the same six colors repeating. Do you actually need to build
  a long string, or is there something smaller the robot needs to remember?
- What's the least information that describes "where the robot is", given
  that every red waypoint looks the same as every other?

**One move**

- If you number the colors 0 to 5, how far is it from color `a` to color `b`
  when `b` comes later in the cycle? When `b` comes earlier, so the robot has
  to wrap round past violet?
- Is there one formula that handles both cases?
- What if the robot is asked to go to the color it's already standing on?
  "The very next" waypoint of that color is how far away?

**Checking yourself**

- Trace `obbvb` by hand: the moves are 1, 3, 6, 1, 5 = 16.
- `vvvvvv` should be 35. Why is the first move 5 but every later one 6?

**Things that could go wrong**

- The input file probably ends with a newline. Will your loop treat it as an
  instruction?
- What should happen with a letter that isn't one of the six colors?
- In some languages, `-1 % 6` is `-1`. What is it in Dart?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: what to remember</summary>

Only the **current color** matters: a number from 0 (red) to 5 (violet).
`'roygbv'.indexOf(letter)` turns a letter into that number.

</details>

<details>
<summary>Hint 2: the formula</summary>

The distance is `(target - current) % 6`. Dart's `%` always gives a result
from 0 to 5 here, even when the subtraction is negative, which handles
wrapping round for you.

</details>

<details>
<summary>Hint 3: the special case</summary>

When that formula gives 0, the robot is going to the same color, so it has
to go a full lap: the distance is 6.

</details>
