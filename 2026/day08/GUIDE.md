# Day 8 guide: Word Pass

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

Start with a seed string. On step N, copy the N letters starting at the Nth
letter, reverse them, and add them to the end. Read the password from the
finished string: `length` letters starting at letter number `start`.

## Things to think about

**Getting the rule exactly right**

- "The N letters that start from the Nth letter" counts from 1. If your
  strings count from 0, which indexes are those?
- Check yourself against the puzzle: after step 1 the string is `abcdea`,
  after step 2 `abcdeacb`, after step 3 `abcdeacbedc`.
- "Password start: 60" also counts from 1. Off-by-one errors are the main
  trap in this puzzle.

**The simple way**

- Could you just build the string until it's long enough, then cut out the
  password? Try it on the example first: it's a good way to check your
  understanding, and a useful slow version to test a fast one against.

**Look at your real input before choosing**

- How big is the password start in your input? How long would the string be?
  Would it fit in memory? (A billion letters is about a gigabyte.)
- After n steps, how much longer is the string than the seed? Is there a
  formula for 1 + 2 + … + n?

**If the string is too big to build**

- Every letter past the seed is a copy of some earlier letter. If you knew
  which one, could you keep stepping back until you reach the seed?
- Given a position, how would you work out which step added it?
- Given that step, where in the reversed copy does the position sit, and
  which letter was it copied from?
- How many times would you have to step back for a position like a billion?

**Things that could go wrong**

- Could the start be bigger than a normal Dart `int` can hold?
- What happens with a very short seed, like one letter? Can step 2 even
  happen?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: how long the string gets</summary>

Step n adds n letters, so after n steps the string is
seed length + n(n + 1)/2 letters long. For a position p letters past the end
of the seed, the step that added it is the first n where n(n + 1)/2 > p,
which is close to √(2p).

</details>

<details>
<summary>Hint 2: where a letter came from</summary>

Step n copies the letters at positions n − 1 to 2n − 2 (counting from 0) and
writes them backwards. So if a position is the k-th letter step n added
(counting from 0), it's a copy of position 2n − 2 − k.

</details>

<details>
<summary>Hint 3: putting it together</summary>

For each password position: while it's past the seed, replace it with the
position it was copied from. When it's inside the seed, read the letter. Test
this against the slow version on the first few thousand letters before
trusting it on the real input.

</details>
