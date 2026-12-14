# Day 1 guide: Dusty Shed

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

The input is a list of IDs, one per line. Find the three IDs that appear most
often and multiply them together.

## Things to think about

**Reading the input**

- Each line is text. How do you turn `"57"` into the number 57?
- What happens to the blank line at the end of most input files? Lines with
  stray spaces?

**Counting**

- You need "how many times does each ID appear". What Dart data structure
  stores a count against each ID?
- The first time you see an ID it has no count yet. How do you handle that?
- Check yourself: in the example, 57 appears 6 times, 43 appears 5 times and
  76 appears 4 times.

**Picking the top three**

- Once you have the counts, how do you get the IDs in order from most common
  to least? Can a map be sorted directly, or do you need to turn it into
  something else first?
- When you sort, are you sorting by the ID or by the count?
- Is the answer the product of the **counts** or the **IDs**? Re-read the
  example: 76 × 57 × 43 = 186276.

**Things that could go wrong**

- What if two IDs are tied for third place? The puzzle doesn't say. Should
  your program notice?
- What if there are fewer than three different IDs?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: the data structure</summary>

A `Map<int, int>` from ID to count. `counts[id] = (counts[id] ?? 0) + 1`
handles the "first time" case in one line.

</details>

<details>
<summary>Hint 2: sorting</summary>

`counts.entries.toList()` gives a list of (ID, count) pairs. Sort it with a
compare function that looks at `.value` (the count). Swap the order of `a`
and `b` in the compare to get highest first.

</details>

<details>
<summary>Hint 3: multiplying</summary>

`take(3)` keeps the first three items. `fold(1, (product, e) => ...)` starts
at 1 and multiplies each item in.

</details>
