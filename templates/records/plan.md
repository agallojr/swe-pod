# <id>: plan

- change: <id>; spec approved <YYYY-MM-DDTHH:MMZ>
- planner: <handle>/<spec|plan>

<!--
Record: changes/<id>/plan.md, for a full change only (PROCESS.md §5,
"Plan"); a light change's brief is its plan. Write for an engineer who has
never seen the code. A plan longer than the code it describes has written
the code instead. Replace every <placeholder>, then delete these comments.
-->

## 1. Goal and approach
<two or three sentences>

## 2. Interface contract
<the public surface tests drive: signatures with types, CLI flags, file
formats, output fields, exact names>

## 3. Global constraints
<the spec's planning instructions, verbatim, as
- P<n>: <the instruction>
then units, tolerances, version floors>

## 4. Tasks
<!--
A build task is the smallest unit a reviewer could reject while approving
its neighbor; one task touches one repo, and two tasks touching a common
file never run at once. Then: the blind-test task only when PROCESS.md §8
calls for one (after: [], so it starts at the go); verify, after every build
task; a Review of T<m> for each build task marked at risk; a doc task when a
requirement changes how a user installs, configures or runs the project;
the whole-change review, after verify; integrate last.
-->
### T<n> <title>
- role: build
- repo: <repo>
- after: [T<n>, ...]
- serves: [R<n>, ...]
- risk: <at risk: <reason>|small>
- touches: <repo>/<path>, ...
- done when: <commands and their expected output>, and the review that
  covers it has no Critical or Important finding

### T<n> Blind tests
- role: test
- after: []
- serves: [<the at-risk requirements with a derivable expected result>]
- done when: one test per scenario served, each run at base with its result
  in the ledger

### T<n> Verify
- role: test
- after: [<every build and test task>]
- done when: an evidence record green at the branch heads

### T<n> Review of T<m>
- role: review
- after: [T<m>]
- done when: a review record of T<m>'s diff from base to head

### T<n> Docs
- role: doc
- repo: <repo>[, <repo>]
- after: [<every build task>]
- serves: [<the user-visible requirements>]
- done when: the writer's report lists the docs found and edited, and its
  commits are pushed

### T<n> Whole-change review
- role: review
- after: [<verify task>, <doc task, if any>]
- done when: a review record over the spec, every repo's diff, the latest
  evidence, the ledger's rulings and the docs, with no Critical or
  Important finding open

### T<n> Integrate
- role: lead
- after: [<whole-change review>]
- done when: merged in depends order on the human's word, kept tests moved
  to tests/<id>/, final report filed

## 5. Test map
<!--
One row per scenario. A scenario checked by a build task's done-when has
Test T<n> done-when. Class is script, agent or live. Keep is keep or
not kept: <reason>.
-->
| Scenario | Test | Class | Expected (s) | Keep |
|---|---|---|---|---|
| R<n>.S<m> | test_R<n>_S<m>_<slug> | <script|agent|live> | <s> | keep |
| R<n>.S<m> | T<n> done-when | script | <s> | not kept: a builder's check |

Expensive runs (each agent- or live-class run; leave out when none):

| Run | Class | Task | Caps | Wall time (s) | Spend (USD) |
|---|---|---|---|---|---|
| <run> | <agent|live> | T<n> | <caps> | <s> | <USD, or unknown> |

## 6. Dependency summary
- parallel: <the task groups that run at the same time>
- longest chain: T<a> -> T<b> -> ...
- shared files: <path>: T<a> before T<b>

## Self-review
- [ ] every requirement maps to a task and every scenario to a test
- [ ] no step says "TBD" or "add tests"
- [ ] names and types agree across tasks
- [ ] every planning instruction is honored
- [ ] every at-risk requirement traces to a test
