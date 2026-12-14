# Day 12 guide: Unfathomable Workshop

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

Rooms have a recursive form (a grid of room names) and a mundane form (a
maze with an opening in the middle of each side). Start from room T, expand
it eight times, deploy every room as a maze, and find the fewest steps from
the left edge to the right edge.

## Things to think about

**How big is it?**

- With your room size, how wide is the final map? How many cells is that?
  Could you ever build it?
- How many expansions can you actually build? That small version is worth
  building anyway: it's how you'll check a faster method.

**Look at one mundane room**

- Where are the openings? Which openings are connected to which inside the
  maze, and how far apart are they?
- Do this for every room. Do you notice a small number of patterns?

**Look at one recursive grid**

- If each child room is just "which doors connect, and how far", what does
  the whole recursive grid look like as a network?
- Along its edges, which child doors actually lead anywhere?
- Does the grid, as a whole, connect its edges in a pattern you recognise?

**Going up a level**

- If a block of rooms behaves like a single room with four doors, how would
  you work out the distances between its doors from the distances of its
  children?
- What kind of shortest-path search handles steps of different lengths?

**Things that could go wrong**

- Your shortcut relies on something being true about the input. Can your
  program check it, instead of assuming it?
- How big do the distances get after eight expansions? Could they overflow?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: rooms are pipes</summary>

Each mundane room connects its four middle doors in some pattern (straight,
corner, T-junction, cross, or nothing), with a distance for each connected
pair. That's all that matters about a room from the outside.

</details>

<details>
<summary>Hint 2: the input is self-similar</summary>

In every recursive grid, only the four middle edge doors lead to other edge
doors, and they connect in the same pattern as that room's own maze. So a
huge block built from a room still behaves like a single pipe with four
doors.

</details>

<details>
<summary>Hint 3: level by level</summary>

Level 0: door-to-door distances inside each maze (breadth-first search).
Level k: treat the recursive grid as level-(k−1) pipes; door-to-door
distances come from Dijkstra over (child, door) points, with "across a child"
costing the child's distance and "into the neighbour" costing 1. T's
left-to-right distance at the top level is the answer.

</details>

<details>
<summary>Hint 4: check it</summary>

Build the real map for zero and one expansions, run a plain breadth-first
search from every left-edge floor cell, and compare with your level-by-level
answer at the same depth.

</details>
