# Day 5 guide: Rhythmic Factory

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

A screen starts at 0. The input is a list of buttons that change the number in
different ways. Find every distinct number you can reach in at most three
presses, and add them up.

## Things to think about

**Reading the buttons**

- The buttons look like `[9]`, `[*9]`, `[/2]`, `[1->9]`, `[oct]`, `[bksp]`.
  How can you find every `[...]` in the input, however it's laid out?
- How will you tell the kinds of button apart? What does each one start with
  or contain?
- Could you turn each button into a small function, "number in, number out",
  so the rest of your code doesn't care which kind it is?

**Each button**

- Some buttons are about the **digits** (append, replace, backspace) and some
  are **arithmetic** (multiply, divide). Which are easier to do as text, and
  which as numbers?
- `[A]` on a screen showing 0 gives A, not "0A". Is there a way to make that
  happen without a special case?
- `[bksp]` drops the last digit. Is there a simple arithmetic way to do that?
  What does it give for a single digit?
- `[oct]`: what Dart method writes a number in base 8?
- `[1->0]` on 101 gives "000". What number is that?
- Check yourself with the puzzle's examples: 123 with `[*11]` is 1353, 118
  with `[/7]` is 16, 123 with `[oct]` is 173.

**Exploring every possibility**

- How many sequences of three presses are there with B buttons? Is that
  small enough to just try them all?
- The question says "at most three": does 0 (no presses) count? Do numbers
  reached in one or two presses count?
- The same number can be reached in different ways. How do you count it only
  once?

**Things that could go wrong**

- Three appends or multiplications can make very big numbers. How big can a
  normal Dart `int` get, and is there a type with no limit?
- What should happen with `[/0]` or a button you don't recognise?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: the search</summary>

Work round by round. Start with the set `{0}`. Each round, press every button
on every number from the last round. Keep everything you've seen in one more
set. Sets remove duplicates for you.

</details>

<details>
<summary>Hint 2: the buttons</summary>

- `[A]`: join the digits as text, then read it back as a number. `"0" + "3"`
  reads as 3, so the 0 rule works on its own.
- `[A->B]`: `replaceAll` on the text, then read it back as a number.
- `[oct]`: `toRadixString(8)`, then read those digits as a normal number.
- `[bksp]`: divide by 10, rounding down (`~/`).

</details>

<details>
<summary>Hint 3: big numbers</summary>

Use `BigInt`, which has no size limit, so large results can't silently
overflow.

</details>
