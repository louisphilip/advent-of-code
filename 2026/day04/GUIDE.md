# Day 4 guide: Perilous Pier

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

Each line is a barcode of colors (`roygbv`), with `?` where a color can't be
read. A printer repeats a list of instructions until the barcode is long
enough. For each barcode, find the shortest list whose repeats match every
readable color, then add those lengths up.

## Things to think about

**What repeating means**

- If the instruction list has 3 colors, which instruction prints position 0?
  Position 3? Position 7? Is there a formula?
- So for a given length, which positions of the barcode must be the **same**
  color?

**Question marks**

- A `?` can be any color. Can it ever stop a length from working?
- Can you just ignore `?` positions?

**Finding the shortest**

- For a given length, how do you check whether it works?
- If you try lengths 1, 2, 3, … in order, when can you stop?
- Is there always an answer? What length is guaranteed to work?

**Checking yourself**

- `?rv` should be 2. Why doesn't length 1 work?
- `??b?????` should be 1, and `???` should be 1 as well.
- The whole example list adds up to 16.

**Speed**

- For a barcode of length n, how many lengths might you try, and how much
  work is each check?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: the formula</summary>

With an instruction list of `length` colors, position `i` is always printed
by instruction `i % length`.

</details>

<details>
<summary>Hint 2: checking one length</summary>

Keep one slot per instruction, all empty to start. For each **known** color,
work out its slot. If the slot is empty, fill it with that color. If it
already holds a different color, this length doesn't work.

</details>

<details>
<summary>Hint 3: when to stop</summary>

Try lengths from 1 upwards and stop at the first one that works. The barcode's
own length always works (just copy it), so the loop always finishes.

</details>
