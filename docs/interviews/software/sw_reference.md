# Software Reference

## Data Structures & Algorithms

### Study Method

Which resources I use to study DSA and how I use them.

#### General

Learn/review:

- The [Tech Interview Handbook](https://www.techinterviewhandbook.org/) is one of the best resources for preparing for SWE interviews
    - Learn/review topics following the [Algorithms Cheatsheet](https://www.techinterviewhandbook.org/algorithms/study-cheatsheet/)
        - Lists topics in priority order
        - For each topic, provides a short summary, explains related implementation techniques, gives related LeetCode problems, and much more
    - Customize a LeetCode study plan according to your needs using [Grind 75](https://www.techinterviewhandbook.org/grind75/)
- [Programiz DSA tutorials](https://www.programiz.com/dsa) is a more comprehensive resource on DSA topics
    - Provides detailed explanations
    - Gives example implementations in multiple popular programming languages
- [NeetCode.io](https://neetcode.io/) is an excellent resource that classifies LeetCode problems by topic
    - Lists both Blind 75 and NeetCode 150 LeetCode problems
    - Provides an algorithms roadmap
    - Can be used to track your progress
    - Has a number of courses, most of which require a paid membership

Implement:

- I implement key algorithms myself and commit them to a private repository
- I use the [LeetCode VS Code extension](https://marketplace.visualstudio.com/items?itemName=LeetCode.vscode-leetcode)
  to solve LeetCode problems in VS Code
    - First I try to solve problems myself
    - Then I compare it to the most upvoted solutions on LeetCode
    - Next I comment what I could have done better
    - Sometimes I reimplement my solution using what I learned
    - I commit these solutions to a private repository

#### Before an online assessment or interview

1. I create a new folder in my LeetCode solutions repo (see the section above for more details)
    - The file path can be customized using the `leetcode.filePath` VS Code setting
2. I solve Leetcode problems that the company has asked in the past
    - Search for relevant Reddit posts
    - Can filter LeetCode problems by company using [LeetCode Patterns](https://seanprashad.com/leetcode-patterns/)
    - There may be an up-to-date repository that sorts Leetcode problems asked by companies by frequency
        - [The repository for 2022](https://github.com/hxu296/leetcode-company-wise-problems-2022) (last updated May 2022)

#### After an online assessment or interview

1. Record technical questions and solutions
2. Finish, clean up, and add comments or research and implement better solution
3. Commit to private repository

### Reference

The notes I wrote while reviewing the main topics listed in the Google Technical Internships Interview Preparation guide.
At the bottom of each section I included a relevant resource that you can go to for more.

#### Merge sort vs quicksort

Comparing two popular sorting algorithms.

| Basis for comparison         | Merge sort                                                                                              | Quicksort                                                                                                            |
| ---------------------------- | ------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Definition                   | Merges two sorted lists of equal size                                                                   | Concatenates two sorted lists with elements that are less and greater than the pivot                                 |
| Space complexity             | $O(n)$                                                                                                  | $O(1)$ (in place)                                                                                                    |
| Time complexity (worst case) | $O(n\log n)$                                                                                            | $O(n^2)$, random pivot minimizes chance of worst case                                                                |
| Efficiency for large $n$     | Efficient for larger arrays, consistent speed                                                           | Inefficient for larger arrays, but fast for small $n$                                                                |
| Dependency of speed on $n$   | Consistent for any $n$                                                                                  | Faster for small $n$, slower for large $n$                                                                           |
| Preferred for                | Linked lists, because merging can be done in $O(1)$ time and space given reference to the previous node | Arrays, because quicksort requires lots of random access which arrays can do in $O(1)$ since elements are contiguous |

For more, see [GeeksforGeeks quick sort vs merge sort article](https://www.geeksforgeeks.org/dsa/quick-sort-vs-merge-sort/).

#### Min and max heaps

A min heap is a complete tree where all paths from root to leaf are non-decreasing.
Since the root node is always the minimum element, min heaps are useful for problems that require accessing or removing
the minimum element efficiently. Similarly, max heaps are used to access or remove the maximum element efficiently.

| Min heap function | Description                                                                                                           |
| ----------------- | --------------------------------------------------------------------------------------------------------------------- |
| Insert            | Insert at the leftmost spot in the last level then heapify up in $O(h)=O(\log n)$                                     |
| Remove min        | Swap the leftmost spot in the last level with the root (min) then heapify down in $O(h)=O(\log n)$                    |
| Build             | Heapify down from root in $O(n)$                                                                                      |
| Heap sort         | Build then remove min $n$ times makes non-ascending order in $O(n\log n)$; could reverse to make non-descending order |

For more, see [Programiz heap sort notes](https://www.programiz.com/dsa/heap-sort).

#### Adjacency list vs matrix

Comparing two popular graph representations.

Characteristics of these graphs:

- $n$ vertices
- $m$ edges
- No parallel edges
- No self-loops

| Basis for comparison      | Adjacency list                                     | Adjacency matrix            |
| ------------------------- | -------------------------------------------------- | --------------------------- |
| Representation            | Linked list of neighbors for each edge             | Rows and cols are the edges |
| Space complexity          | $\Theta(n+m)$                                      | $\Theta(n^2)$               |
| incidentEdges($v$)        | $\text{deg}(v)$                                    | $\Theta(n)$                 |
| areAdjacent($v$, $w$)     | $\text{min}(\text{deg}(v), \text{deg}(w))$         | $\Theta(1)$                 |
| insertVertex($o$)         | $\Theta(1)$                                        | $\Theta(n)$ amortized       |
| insertEdge($v$, $w$, $o$) | $\Theta(1)$                                        | $\Theta(1)$                 |
| removeVertex($v$)         | $\text{deg}(v)$                                    | $\Theta(n)$ amortized       |
| removeEdge($e$)           | $\Theta(1)$                                        | $\Theta(1)$                 |
| removeEdge($v$, $w$)      | $\Theta(\text{min}(\text{deg}(v), \text{deg}(w)))$ | $\Theta(1)$                 |

For more, see Programiz [adjacency list](https://www.programiz.com/dsa/graph-adjacency-list) and
[adjacency matrix](https://www.programiz.com/dsa/graph-adjacency-matrix) notes.

#### Breadth-first vs depth-first search

Comparing two popular search algorithms.

| Basis for comparison  | Breadth-first search                  | Depth-first search |
| --------------------- | ------------------------------------- | ------------------ |
| Edge types            | Discovery and cross                   | Discovery and back |
| Implemented using     | Queue                                 | Stack              |
| Used for              | Shortest path from root to any vertex | Topological sort   |

Common features:

- Discovery edges make a spanning tree
- Can be used to detect cycles and count components

For more, see Programiz [BFS](https://www.programiz.com/dsa/graph-bfs) and [DFS](https://www.programiz.com/dsa/graph-dfs) notes.

#### Greedy algorithms

- Dijkstra: finds shortest path of directed graph with nonnegative edge weights
    - Checks `D(u) + w(u, v)` for being less `D(v)` in RELAX.
- Kruskal: find MST using min heap of edge weights in $O(m\log n)$
- Prim: find MST of undirected graph
    - Checks `w(u, v)` for being less than `D(v)` in RELAX.

For more, see [Programiz greedy algorithms notes](https://www.programiz.com/dsa/greedy-algorithm).

#### NP-complete

Definitions:

- $P$: all decision problems that can be solved in polynomial time
- $NP$: all decision problems for which the instances where the answer is "yes" have proofs that can be verified in
  \[nondeterministic\] polynomial time
    - Has an efficient verifier, but **may not** have an efficient solver
- NP-complete: all problems in $NP$ which can be reduced to any other $NP$ problem in polynomial time
    - Has an efficient verifier, but **does not** have an efficient solver
- NP-hard: all problems that are reducible to a known NP-complete problem (like boolean satisfiability, SAT)
    - Any NP-complete problem can be reduced to any NP-hard problem in polynomial time &rarr;
      all NP-complete problems can be reduced to any NP-hard problem in polynomial time &rarr;
      if there is a solution to one NP-hard problem in polynomial time, there is a solution all $NP$ problems in
      polynomial time

For more, see [this StackOverflow answer](https://stackoverflow.com/questions/1857244/what-are-the-differences-between-np-np-complete-and-np-hard/1857342#1857342).

Proving a problem $P$ is NP-complete:

1. Prove that $P$ is in $NP$
    - Show what kind of proof for instances where the answer is "yes" can be checked in polynomial time
2. Prove that $P$ can be reduced to a $NP$ problem in polynomial time
    - Give a polynomial time algorithm that transforms instances of a known NP-complete problem into instances of $P$
      with the same answer

Popular problems:

- Traveling salesman: Given a list of cities and the distances between each pair of cities,
  what is the shortest possible route that visits each city exactly once and returns to the origin city?
- Knapsack: Given a set of items, each with a weight and a value,
  determine the number of each item to include in a collection so that the total weight is less than or equal to
  a given limit and the total value is as large as possible

## Software Development Concepts

Be able to explain concepts in your own words and give examples of you applying them.

### Agile

- Iterative software development
- Purpose: rapid delivery of high quality software
- Documenting and resolving issues
- Kanban vs Scrum

![Agile vs Waterfall Development](../../assets/agile_vs_waterfall.png)

### Testing

- Test-driven development
- Black vs white box testing
- How to develop a test plan
- Types of tests: unit, integration, functional, regression
- Fault injection
- Corner cases
- Root-cause analysis
- Parts of a good bug report

## Coding for Hardware Roles

Hardware interviews ask for light coding, mostly bit manipulation and scripting.

### Bit manipulation

- Set, clear, toggle, and test bit `k`: `x | (1 << k)`, `x & ~(1 << k)`, `x ^ (1 << k)`, `(x >> k) & 1`
- `x & (x - 1)` clears the lowest set bit, and `x & -x` isolates it
- `x && !(x & (x - 1))` tests for a power of two
- Count the set bits by clearing the lowest one until none are left, in $O(\text{set bits})$
    - SystemVerilog's `$countones` counts them
- Reverse the bits with a shift loop in $O(n)$, or in $O(\log n)$ steps by swapping adjacent bits, then pairs, then
  nibbles, and so on, with masks (`0x55555555`, `0x33333333`, `0x0F0F0F0F`)
- XOR cancels pairs: `a ^ a == 0`
- Counting trailing zeros is a priority encoder: isolate the lowest set bit, then convert one-hot to binary

### Arrays and strings

- Reverse in place with two pointers, in $O(n)$ time and $O(1)$ space
- Two pointers or a sliding window replace nested loops: $O(n)$, not $O(n^2)$
- Find the one missing or duplicate value in $1..n$ by XOR-ing the values with $1..n$,
  or from the difference between their sum and $n(n+1)/2$

### Complexity and pointers

- State the time and space of every approach
- Call out the step from brute force to optimized, such as hashing or sorting to remove an $O(n^2)$
- Narrate the edge cases: empty input, overflow, duplicates
- `p + i` advances `i * sizeof(*p)` bytes
- Pointer bugs: off-by-one, null dereference, aliasing, use-after-free

### Scripting and parsing

- Python's `re` parses a log, and `subprocess` drives a build
- Tcl scripts most EDA tools
- Parse a stream with a state machine, like an RTL FSM

### Concurrency

- A semaphore is a counter guarding $n$ resources
    - Wait blocks while it's zero, then decrements it
    - Signal increments it, and wakes a waiter
- A mutex has an owner, which alone unlocks it; any thread can signal a semaphore
- A producer and a consumer share a bounded queue, a semaphore each for its empty and full slots, and a mutex:
  a [FIFO](../../digital_design/cdc_fifos.md) with backpressure
- Compare-and-swap atomically writes a new value only if the old one is still there
    - Retrying it in a loop builds a lock-free queue
    - ABA: the value changes and changes back between the read and the swap, which then wrongly succeeds
- Spinning wakes fastest but burns cycles; blocking frees the processor but costs context switches

## Standard questions

- Parse a string into a dictionary
- Partition a list in place, moving one value to the end
- Simple multithreading, such as two threads alternating
- How a semaphore works
- Object-oriented design: inheritance and polymorphism
    - See [40+ OOPs Interview Questions and Answers](https://web.archive.org/web/20241201171115/https://www.interviewbit.com/oops-interview-questions/)
- Running statistics over a string's prefixes
- Compare strings under character shifts (subsequence check)
- Prune a tree from its leaves, level by level
- A data structure for a stream of timestamped updates and corrections
- Evaluate a nested expression string
- Multiply arbitrarily large numbers given as strings
- Sort a string's characters
- Reverse a string in place
- Find the duplicate or unique value in an array
- Bit manipulation: check, set, clear, and toggle a bit; count and reverse bits; isolate the lowest set bit
- Python: data types, lists vs arrays, why NumPy is fast
- C/C++ and embedded C fundamentals
    - See [Top Embedded C Interview Questions](https://web.archive.org/web/20260612021224/https://www.interviewbit.com/embedded-c-interview-questions/)
- Pointer arithmetic, swaps, and aliasing
- Scripting: parse a log, automate a flow
- Brainteasers
