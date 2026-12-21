# Doc: the plan

The change's tasks and its progress. Every size has one. It is what a
member reads for its task, what lets anyone resume after a context loss,
and what "where are we?" is answered from. Trust it and the git logs over
memory.

- **Path:** `changes/<id>/plan.md`.
- **Written by:** the Tasks, in a full change the spec author or a fresh planner, else
  the lead at the go. The Progress, the lead, appending each member's own lines as the
  member returns them (below). The Outcome, the lead at integrate.
- **Read by:** every role, except that the test agent reads only its own
  task's entry.

## Tasks

One entry per task, in the order they can run:

```markdown
### T3 VQLS backend
- role: build
- repo: qutil
- after: [T1]
- serves: [R1]
- risk: at risk: a wrong solve shows only in the converged solution
- touches: qutil/linsolve/vqls.py, qutil/tests/test_vqls.py
- honors: [P1]
- done when: `pytest qutil/tests/test_vqls.py` passes at the branch head
```

- **role** is the pod role's word alone: `build`, `test`, `review`, `doc`,
  `lead`.
- **honors** names the spec's planning instructions (`P<n>`) the task
  carries out; omit it when there are none.
- A build task is the smallest unit a reviewer could reject while
  approving its neighbor, in one repo. Two tasks touching a common file
  never run at once: one is in the other's `after`. Its done-when is
  commands and their expected output only, never a review.
- `after` holds only the tasks whose output a task needs and those that
  share a file with it. A task id is `T`, a number and an optional
  lowercase letter, the letter for a mesh shard (`T7a`).
- The tasks a change has, by size (the process, "Sizes"):
  - a build task per unit of work; a spike has only one;
  - a blind-test task, `role: test`, `after: []`, when the test plan has a
    blind test; a test task for a routed suggestion adds
    `- suggestion: <the for-the-test-agent part>`;
  - in a full change, `### T<n> Review of T<m>`, `role: review`,
    `reviews: T<m>`, for each build task at risk;
  - in a full change with a user-visible requirement, a doc task per repo,
    `role: doc`, after that repo's build tasks;
  - the whole-change review, `role: review`, `reviews: change`,
    `verify: <environment class|any>`, after every build, test and doc
    task: the class a planning instruction names for verify, else the
    review's `placement:`, else `any`;
  - the integrate task last, `role: lead`.
- Before filing the Tasks, check: every requirement is served by a task
  and every scenario has a test plan row; no entry says "TBD" or "add
  tests"; names and types agree across tasks; every planning instruction of
  the spec is in some task's `honors`.

## Progress

The last section, append only: one event per line,
`- <YYYY-MM-DDTHH:MMZ> <event>`, a continuation line indented two spaces.
Only the lead writes the Progress and the Outcome. A member returns its own
task's lines, each a full Progress line, `- <UTC> <event>`, stamped with the
minute it writes it: locally in its lines file, `<worktree>.lines` beside
its task's worktree, written whole as its last step; on the mesh in its
result. The lead appends them at the end of the Progress as written,
stamping any line that lacks the `- <UTC> ` prefix with the minute it reads
it, then files the plan, so two members finishing at once never write the
same file. Every event takes one of these forms; none is free-form.

Written by a member, for its own task:

```
T<n> <DONE|DONE_WITH_CONCERNS|BLOCKED|NEEDS_CONTEXT>[, <repo> <sha7>..<sha7>][, unit <p>/<n> pass][: <one line>]
T<n> concern: <text>
T<n> disputed test: <test>; spec clause: <clause>
T<n>.TS<k> suggestion: for the test agent: <the risk, the input, the failure expected>
  for the reviewer: <repo>/<path>:<line>, <what is fragile there>
T<n> at base: <test> fail (<reason>)[, ...]
T<n> harness error: <test>, attempt <k>/2
T<n> review[ r<k>]: <pass|fix>; <k> Critical, <k> Important, <k> Minor; <review file name>
```

Written by the lead:

```
go by <handle>; branches change/<id>: <repo> <sha7>[, <repo> <sha7>]
dispatch T<n>[ fix <r>/<cap>] -> <role> (<local|mesh>, <env class|any>); at <repo> <sha7>[, ...]
T<n> sent back: <why>
T<n> not dispatched: <reason>
T<n> withdrawn: <why>; on <handle>'s word
T<n>.TS<k> -> <test|review>[: <outcome>]
approval reopened for R<n>[, R<m>]; held T<a>[, T<b>]
size <old> -> <new> by <handle>
plan skimmed by <handle>
ask: <handle> before T<n>: <run>; <reason>
Ruling: <what>; <why>; <cost if wrong>
Ruling: T<n> findings parked: <which>; <why>; <cost if wrong>; on <handle>'s word
standard S<n> <added|changed|removed>: <title>; on <handle>'s word
handoff to <handle>: <the next step>
stalled ask: <handle> asked to finish, merge or abandon
merged change/<id>: <repo> <sha7>[, <repo> <sha7>] by <handle>
refused <space path>: <profile|reference|id|lane>
migrated from the older forms: <what was carried>
```

A status line's one line says what was done; a doc task's names the docs
found and the ones edited. A `standard` line records an amendment to the
space's standards (the standards' definition, "Amendments"); a refresh
after a stale report gives one `changed` line per entry. Progress lines
carry no code and no value the code computed.

### Task states

Read from the Progress, the first that holds:

1. **done.** A build, test or doc task: its newest status line is DONE or
   DONE_WITH_CONCERNS, newer than its newest dispatch and not followed by
   a `sent back` line; and a build task with a `Review of` task is done
   only once that review is closed. A review task: its review is closed.
   The integrate task: a `merged` line.
2. **blocked.** Its newest status line, newer than its newest dispatch, is
   BLOCKED or NEEDS_CONTEXT, or a `not dispatched` line names it with no
   dispatch newer.
3. **dispatched.** A dispatch line names it.
4. **ready.** Not held, and every task in its `after` is done.
5. **waiting.** Anything else.

A review is **closed** when its task's newest review line is `pass`, or a
parking ruling names that task and ends `on <handle>'s word`. Its **open
findings** are the Critical and Important counts of that newest line while
it is not closed. Minor findings stay open until integrate.

## Outcome

Written at integrate, above the Progress, and given in chat:

```markdown
## Outcome
- verified by: <review file name>
- merged: <repo> <sha7>[, ...]
- kept tests: <test>[, ...]; not kept: <test>: <reason>
- parked findings: <T<n> <Severity> <repo>/<path>:<line>>, or none
- test suggestions: <T<n>.TS<k>: <tested <test>|declined: <reason>>>, or none
```

## Form

```markdown
# <id>: plan

- change: <id>
- planner: <handle>/<spec|plan|lead>

## Tasks
### T<n> <title>
- role: <build|test|review|doc|lead>
- ...

## Progress
- <YYYY-MM-DDTHH:MMZ> <event>
```
