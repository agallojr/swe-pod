# <id>: plan

- change: <id>; spec approved <YYYY-MM-DDTHH:MMZ>
- size: <trivial|small|medium|large>
- planner: <handle>/plan
- base commit set: {space: <sha7>, <repo>: <sha7>, ...}
- code branches: change/<id> in <repo>[, <repo>]

<!--
Record: changes/<id>/plan.md. Write for an engineer who has never seen the
code or the spec; hold the decisions they cannot make alone. Sections 1 to 10
cover all downstream work as a dependency graph. The change is planned once
Self-review is filled in. Replace every <placeholder>, then delete these
comments.

The plan's length goes by the size (PROCESS.md §4 and §9). A medium or large
plan has every section below; a large one is written by a fresh planner. A
small plan is terse: keep sections 1, 2 (only where the tests drive a public
surface), 5 (its one build task), 6 (the risk table and the one test task,
with no expensive-runs table), 7 (the whole-change review, Critical and
Important findings only), 8, 9 (a row for every scenario) and Self-review, with
their numbers, and leave out 4 File map, 10 Dependency summary and Questions
for the spec, and 3 Global constraints unless the spec has planning
instructions, which section 3 then holds alone.

A trivial plan is a stub, by the spec author: keep sections 1 (one
sentence), 5 (its one build task, whose done-when checks every scenario), 6
(the one test task, verify only), 8, 9 and Self-review, with 3 when the spec
has planning instructions, holding them alone, and nothing else: no risk
table and no review task.
-->

## 1. Goal and approach
<two or three sentences>

## 2. Interface contract
<the public surface the project-level tests drive: signatures with types, CLI
flags, file formats, output fields, exact names>

## 3. Global constraints
<copied verbatim from the spec: its planning instructions, as
- P<n>: <the instruction>
then units, tolerances, version floors, naming rules>

## 4. File map
| Repo | File | Create or change | One responsibility | Task |
|---|---|---|---|---|
| <repo> | <path> | <create or change> | <one responsibility> | T<n> |

## 5. Tasks
<!--
One entry per build task: the smallest unit with its own test cycle that a
reviewer could reject while approving its neighbor. Steps pin exact values and
assertions, and give a function body only for an algorithm the signature and
tests leave open. Each entry has a risk line. A builder's test is a unit test
or, in a repo with no unit suite, a check in the build task's done-when.
Each task takes its runs and needs from its role's entry in the placement
(pod.yaml): local gives runs: local and needs: any; a class gives runs: mesh
and needs: <class>. A planning instruction that governs the task wins, as
PROCESS.md section 11 rules.
-->
### T<n> <title>
- role: build
- repo: <repo>
- after: [T<n>, ...]
- runs: <local|mesh>
- needs: <environment class|any>
- serves: [R<n>, ...]
- risk: <at risk|small>: <reason>
- touches: <path>, ...
- consumes: <interface> from T<n>
- produces: <interface>
- steps: <test first, watch it fail, minimal code, watch it pass, commit;
  with exact values and assertions>
- done when: <commands and their expected output>, and the review that
  covers it has no Critical or Important finding

<!--
A medium or large plan has one doc task exactly when a requirement is
user-visible; a trivial or small plan has none, and its build task's
done-when covers the docs the change touches. A requirement is user-visible
when it changes how a user installs, configures or runs the project, or what
they see when they do. The doc task, `role: doc`, comes after every build
task, and the whole-change review comes after it. Without one, leave this
entry out.
-->
### T<n> Docs (medium or large, user-visible)
- role: doc
- repo: <repo>[, <repo>]
- after: [<every build task>]
- runs: <local|mesh>
- needs: <environment class|any>
- serves: [<the user-visible requirements>]
- touches: <the user docs known now: manual, installation, the guide parts
  of a README; the writer edits those it lists under ## Docs found, and in a
  large change creates a missing manual>
- done when: the writer's report lists the docs found, edited, created and
  not created, and its commits are pushed. A doc task is done once it has
  reported; its docs close with the whole-change review.

## 6. Test tasks
<!--
Every test the plan lists names the risk it covers, and the plan lists no
test without one. The plan's risk table picks the requirements that get blind
tests; a trivial plan has none and no risk table. At every size, a test agent
runs verify. A small or trivial plan has one test task, after the build task
and (small) the whole-change review: it writes the blind tests of the
requirements at risk, any routed suggestions and replacements, then runs
verify (PROCESS.md §6, One test task); keep the One test task entry below and
leave out the other test entries and the expensive-runs table. A small,
medium or large plan first has the risk table, one row per requirement; a
medium or large plan then has the expensive runs: every agent-class or live-class run the
plan lists, with its wall time in s, its spend in USD and its caps, and a
Total row. A script-class check gives its expected run time only, in the test
map. An estimate is not a quota; the ask point is twice it. A requirement at
risk gets blind project-level tests from the test-writing task; one not at
risk gets only its builder's tests. A medium or large plan that marks no
requirement at risk has no test-writing task: leave that entry out. A live or
heavy test is listed only to reproduce a reported defect and confirm its fix,
one run at base and one at the branch head, or with the reason no cheaper
check can show the behavior.
-->
Risk:

| Requirement | Risk | Reason |
|---|---|---|
| R<n> | <at risk|small> | <the reason> |

Expensive runs:

| Run | Class | Task | Runs | Wall time (s) | Spend (USD) | Caps |
|---|---|---|---|---|---|---|
| <run> | <agent|live> | T<n> | <k> | <s> | <USD> | <caps> |
| Total | | | <k> | <s> | <USD> | |

Twice the estimate, the ask point: <s> s or <USD> USD.

### T<n> Project-level tests of the requirements at risk (medium or large)
- role: test
- after: []
- runs: <local|mesh>
- needs: <environment class|any>
- serves: [R<n>, ...]
- done when: one test per scenario the task covers in the test map (those
  of the requirements at risk), each
  with its cost class, expected_s, deliverables and the risk it covers, each
  run at the base commit set, with its result in the ledger

### T<n> One test task (small or trivial only)
- role: test
- after: [<the build task>, <the whole-change review, in a small change>]
- runs: <local|mesh>
- needs: <the environment class the tests require>
- serves: [R<n>, ...]
- done when: the blind tests of the requirements at risk (none in a trivial
  change), any routed suggestions and replacements, each run at the base
  commit set with its result in the ledger; then an evidence record as the
  verify entry below gives it

### T<n> Builder test suggestions
- role: test
- after: [<every build task>]
- runs: <local|mesh>
- needs: <environment class|any>
- done when: every suggestion the lead routed to the test agent, for a risk
  no planned test covers, is tested or declined with a reason; with none
  routed, the task does not run

### T<n> Verify (<environment class>)
- role: test
- after: [<every build and test task>]
- runs: <local|mesh>
- needs: <the environment class the tests require>
- done when: an evidence record with selection: targeted and touched:, with a
  result for every scenario (the done-when checks rerun), each affected
  repo's unit suite and every declared quality check, and for every
  regression test its result, not-selected when the selection does not pick
  it

## 7. Review tasks
<!--
The reviews go by the size. A trivial change has none: leave this section's
entries out. A small change has one review, the whole-change review, which
reports Critical and Important findings only. A medium change has one review per wave of build tasks when it has
more than one wave, and the whole-change review. A large change has one
review per wave of build tasks, a review of each build task marked at risk
(its entry has `- risk: at risk`), and the whole-change review. A wave is a
group of build tasks the dependency summary runs together, and its review
covers those of them not reviewed alone. A plan whose build tasks form one
wave, at any size, has one review, the whole-change review. It covers every
build task, those marked at risk included: leave out the other two entries,
and the whole-change review comes after the build tasks and before verify. In
a large change, a wave whose build tasks are all marked at risk has no wave
review: their own reviews cover it.
-->
### T<n> Review of wave <w>
- role: review
- after: [<the build tasks of wave w not reviewed alone>]
- runs: <local|mesh>
- needs: <environment class|any>
- done when: a review record over those tasks' diffs from base to head

### T<n> Review of T<m>
- role: review
- after: [T<m>], a build task whose entry has risk: at risk
- runs: <local|mesh>
- needs: <environment class|any>
- done when: a review record for T<m>'s diff from base to head

### T<n> Whole-change review
- role: review
- after: [<verify task>], at its first green run; with one wave, [<every
  build task>], before verify; and the doc task, when there is one
- runs: <local|mesh>
- needs: <environment class|any>
- done when: a review record over the spec, the plan, every repo's diff, the
  latest evidence when there is one, and the ledger's deferred minors and
  rulings, and with a doc task the writer's docs

## 8. Integrate task
### T<n> Integrate
- role: lead
- after: [<verify task>, <whole-change review>]
- runs: local
- needs: any
- docs: <docs this change touches>
- open plans: <open plans that depend on this change>
- tests: <the kept tests to promote, and the superseded or stale tests to
  move out>
- done when: merged in depends order on the human's word; kept tests
  promoted, superseded and stale tests moved out; pins advanced; final
  report filed with its test cost

## 9. Test map
<!--
One row per scenario, and one per regression test the plan names for a risk,
keyed <change>/<value>. Class is script, agent or live. Keep is `keep` or
`not kept: <reason>`; a regression test's row is keep, as it stays in
tests/. A scenario checked in a build task's done-when has Test
T<n> done-when, Written by T<n>, and needs no test file.
-->
| Scenario | Test | Class | Risk it covers | Expected (s) | Keep | Written by | Unit tests that also cover it |
|---|---|---|---|---|---|---|---|
| R<n>.S<m> | test_R<n>_S<m>_<slug> | <script|agent|live> | <at risk: the part of the risk it covers> | <s> | keep | T<n> | <repo>/<path> |
| R<n>.S<m> | T<n> done-when | script | <small: the risk it covers> | <s> | not kept: a builder's check | T<n> | none |
| <change>/<value> | <test name> | <agent|live> | <the risk of this change it covers> | <s> | keep | <change> | none |

## 10. Dependency summary
- parallel: <the task groups that run at the same time>
- longest chain: T<a> -> T<b> -> ...
- shared files: <path>: T<a> before T<b>, never at the same time

## Self-review
- [ ] every requirement maps to a build task
- [ ] every scenario maps to a test
- [ ] no step says "TBD", "handle edge cases" or "add tests"
- [ ] names and types agree across tasks
- [ ] every task has role, after, runs and done-when
- [ ] every planned test names the risk it covers
- [ ] every agent- and live-class run has its wall time, spend and caps, with the totals
- [ ] a live or heavy test is listed only to reproduce a reported defect and confirm its fix, or with the reason no cheaper check can show the behavior
- [ ] the reviews follow section 7 for the change's size
- [ ] a medium or large plan has a doc task exactly when a requirement is user-visible, and a trivial or small plan has none
- [ ] a small or trivial plan has the sections the terse or stub plan keeps, and no other

## Questions for the spec
<!--
Sort each question into one group. Group (c) goes to the human in one
message, most important first.
-->
### (a) Answered
1. <question>: <the answer, with the spec clause>

### (b) Minor, with the default planned
1. <question>: <the default planned, as listed under the spec's Open calls>

### (c) For the human
1. <question>: <why the answer changes what gets built>
