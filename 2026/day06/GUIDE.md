# Day 6 guide: Obscured Airfield

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

The input lists which lights are wired to which. The lights really form a
square grid, but the input doesn't say where each light sits. Find the ID of
the light in the exact middle.

## Things to think about

**Reading the input**

- `5-7,6,2` is one light, a dash, then a comma-separated list. Which String
  methods split it into 5 and [7, 6, 2]?
- Wires work both ways, and the manual might only mention a wire from one end.
  When you read `5-7`, which **two** entries in your map need updating?
- Some lights never get a line of their own. In the example, light 4 only
  appears after a dash. Does your map still include it?
- The same wire could be written twice (as `1-2` and `2-1`). What data
  structure makes that harmless?
- Check yourself: the example has 9 lights. Light 6 has 4 neighbours, and the
  corners (4, 2, 3, 7) have 2 each.

**Finding the middle**

- You can't see positions, only connections. What makes the middle light
  different from every other light, judging only by who's wired to whom?
- How many neighbours does a corner have? A light on an edge? A light inside?
  Which lights can you identify for certain that way, and is the middle one?
- Think about distance: the fewest wires you'd walk along to get from one
  light to another. How far is the middle from each corner?
- If you peeled away the outer edge of the grid, what would be left?
- If there are N lights, how wide is the grid? For there to be exactly one
  middle, what must be true of that width?
- "Large" grid: if your idea compares every light with every other light, how
  slow would that be for a million lights?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: what kind of problem is this?</summary>

Lights and wires are a **graph**: the lights are points (nodes) and the wires
join them (edges). The grid's shape is hidden in the connections. You're
looking for a property of the middle light that you can measure from the
connections alone.

</details>

<details>
<summary>Hint 2: counting neighbours</summary>

In a grid, corners have 2 neighbours, lights on an edge have 3, and lights
inside have 4. That finds the corners and edges for certain, but the middle
light has 4 neighbours like every other inside light. Neighbour counts alone
aren't enough, but they do let you find **the four corners**.

</details>

<details>
<summary>Hint 3: distance</summary>

In an n × n grid (n odd), the middle light is exactly n − 1 wires from
**every** corner, and it's the only light that is. A **breadth-first search**
(BFS) from a light finds its distance to every other light.

</details>

<details>
<summary>Hint 4: another way, peeling</summary>

Remove every light on the outer edge: the ones with fewer than 4 neighbours.
What's left is a smaller grid, two lights narrower. Repeat, counting only
neighbours that haven't been removed yet. When one light is left, it's the
middle.

</details>

<details>
<summary>Hint 5: speed and sanity checks</summary>

- A BFS from **every** light is about N² steps for N lights: far too slow for
  a million lights. BFS from just the 4 corners is about 4N.
- The grid is √N wide, and only an odd width has a single middle. Check this
  and stop with a clear error if it isn't.
- If your method finds no middle or more than one, throw an error instead of
  picking one.

</details>
