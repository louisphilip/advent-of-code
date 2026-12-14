# Day 7 guide: Lava Flows

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

Each line places one named location: at a fixed position, at an offset from
another location, or halfway between two others. The lines are in no useful
order, and many have nothing to do with the shovel. Find where `SHOVEL` is.

## Things to think about

**Reading the input**

- There are three shapes of line. How will you tell them apart and pull out
  the names and numbers? Would a regular expression for each shape help?
- Offsets look like `+17,-161` and even `-0`. Does `int.parse` accept a
  leading `+`?
- What will you store for each location so you can work it out later?

**The order problem**

- The lines aren't in order: `C is -91,+60 from D` comes before you know
  where D is. Can you work things out in the order you read them?
- If you start from SHOVEL, what do you need to know first? And what does
  *that* need? Where does it stop?
- Draw the example as a tree with SHOVEL at the top. Which locations never
  appear in it?

**Decoys and duplicates**

- `G is +0,-0 from H`, but H is never defined. Should that be an error?
  When?
- If your input has thousands of decoys, does your approach waste time
  working them all out?
- The example never does this, but **the real input describes some
  locations more than once**, and some of those descriptions lead nowhere.
  Look for a name that starts more than one line. What should happen when one
  description is a dead end and the other works? When both work, should they
  agree?

**Things that could go wrong**

- Could the same location be needed twice? Would you work it out twice?
- What if A depends on B and B depends on A? How would your program notice,
  instead of looping forever?
- If you solve it with a function that calls itself, how long a chain can it
  handle before Dart runs out of stack space?
- "Exactly halfway" between 0 and 1 is 0.5. Can your numbers hold that? What
  about halfway between two halves? Would `double` be exact enough, or could
  rounding creep in?

**Checking yourself**

- The puzzle gives every step: B = 10623,13546, D = 10501,13717,
  C = 10410,13777 and SHOVEL = 10185,13797.

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: store, don't calculate yet</summary>

Read every line first and store it as a **rule** that says which other names
it needs and, once those are known, where its location is. Since a name can
have several rules, a list of (name, rule) pairs works better than a map from
name to one rule.

</details>

<details>
<summary>Hint 2: work forwards</summary>

Start with what you know for certain: the `is at` lines. Then keep running
any rule whose inputs are all known, remembering each location the first time
it's found. A location is found as soon as **any** of its rules can run. Dead
ends and circles just never become runnable, so they can't trap you.

</details>

<details>
<summary>Hint 3: doing it efficiently</summary>

Scanning every rule again and again until nothing changes works, but you can
do better. For each rule, count how many inputs are still unknown, and keep a
list of the rules waiting on each name. When a name becomes known, lower the
count of everything waiting on it; a rule whose count reaches 0 can run. Each
rule then runs at most once.

</details>

<details>
<summary>Hint 4: exact halves</summary>

Halving only ever creates fractions with a power of 2 on the bottom (1/2,
1/4, 1/8, …). You can store a number as (top, number of halvings) using
`BigInt`, which is exact no matter how many halvings there are.

</details>
