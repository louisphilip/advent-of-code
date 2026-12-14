# Day 10 guide: Icy Expanse

Questions and hints for working it out yourself. Nothing here gives the
answer; for the full solution, see `README.md` and `solution.dart`.

## The goal

Each region is a maze with robots (`@`) and shelters (`S`). One instruction
moves one robot one step. Robots can't walk on crystals (`#`) or share a
tile. Find the fewest instructions to get every robot into its own shelter,
for each region, and multiply the answers.

## Things to think about

**Reading the input**

- Regions are separated by blank lines. How will you split them? What about
  the last region, which has no blank line after it?

**One robot at a time**

- If there were only one robot, how would you find the fewest steps to the
  nearest shelter in a maze? What search gives shortest routes on a grid?

**Several robots, ignoring blocking for now**

- Robots are interchangeable: it doesn't matter which one ends up in which
  shelter. If you knew every robot's distance to every shelter, how would you
  choose who goes where?
- Is "each robot goes to its nearest shelter" always right? What if two
  robots have the same nearest shelter?
- How many ways are there to pair 10 robots with 10 shelters? Could you try
  them all?

**Blocking**

- Robots can't pass through each other. Can you find a small corridor where
  that forces extra moves?
- Suppose robot A is walking to its shelter and robot B is in the way. A and
  B are interchangeable. What if they swapped jobs? Does the total distance
  change?
- If you can't convince yourself, how could you **test** it? Could you write a
  slow program that tries every possible sequence of moves on a tiny map?

**Things that could go wrong**

- What if a region has more shelters than robots? Fewer?
- What if some robot can't reach any shelter?
- How big can the product of all the regions get?

## Hints

Open these one at a time; each gives away a little more than the last.

<details>
<summary>Hint 1: distances</summary>

Run a breadth-first search from each robot to get its walking distance to
every shelter. That gives you a table: one row per robot, one column per
shelter.

</details>

<details>
<summary>Hint 2: blocking doesn't matter</summary>

Whenever robot A is blocked by robot B, swap their destinations: B continues
along A's route, A heads for B's shelter. The total distance doesn't go up.
So the answer is just the cheapest way to pair robots with shelters. A
brute-force search over all move sequences on tiny maps is a good way to
check this.

</details>

<details>
<summary>Hint 3: the pairing</summary>

"Give each robot a different shelter, minimising the total" is the
**assignment problem**. The **Hungarian algorithm** solves it efficiently. If
there are only a handful of robots per region, trying every pairing might
also be fast enough: check your input.

</details>
