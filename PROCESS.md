# SWE Pod process

The SWE Pod process, written as instructions to the agent doing the work.
Each rule names the role it binds; "you" means the role a section
addresses. The human needs no command (§13).

- This file is the process. A Project Space keeps no copy of it and pins no
  version: every space follows the swe-pod checkout installed on the node.
  Archived records written under an earlier version are never edited.
- Running a pod on the agent mesh adds the rules in `MESH.md` beside this
  file. Without a mesh you never need it.
- Role definitions cite this file as `PROCESS.md §<n>`. Record formats are
  the templates in `templates/records/<kind>.md`; write every record from
  its template.

## 1 Shape of a project

A project is one Project Space plus the code repos it names. A project whose
deliverable is not code (a document, a paper) has a deliverable repo, under
the same rules.

| Thing | Lives in |
|---|---|
| Specs, plans, ledgers, briefs, reports, reviews, evidence, decisions, handoffs, `STATUS.md` | Project Space |
| Project-level tests: a change's blind tests, and the kept regression suite | Project Space |
| Code, unit tests, docs that ship with the code | Code repo, on `change/<id>` until merged |
| Mesh task messages and agent ids | Mesh bus, never the Project Space |

Never commit a process record or a project-level test to a code repo.

### pod.yaml

```yaml
pod: 1
project: fvm-vqls
repos:
  qutil: {remote: "<url>"}
  fvm:   {remote: "<url>", branch: develop}
depends: {fvm: [qutil]}      # merge order: qutil before fvm
placement:                   # optional; see MESH.md. Absent: every role local
  test: linux-server
```

- `repos:` names each code repo's remote and, when it is not `main`, its
  default branch.
- `depends:` is the merge order (§10).
- Ignore the `process:`, `pin:` or `gates:` lines of older spaces.

### Branches

- The Project Space has one branch, `main`. Work in flight is kept apart by
  folder, `changes/<id>/`.
- Lead: at the go, in each code repo the spec names, and only those, create
  one branch `change/<id>` from the head of that repo's default branch and
  push it. Record the base of each in the go line:
  `go by <handle>; branches change/<id>: <repo> <sha7>[, <repo> <sha7>]`.
  Without the space's access grant (§11), give the human the two commands
  instead and wait:

  ```
  git -C <checkout> branch change/<id> origin/<branch>
  git -C <checkout> push origin change/<id>
  ```

- No other branch is pushed. Never create a branch unless you are the lead
  at the go. Never force-push. Merge or delete a branch only on the human's
  word (§10).
- A repo the spec does not name gets no branch; verify uses the head of its
  default branch.
- Every `git add`, `commit` and `push` is `git -C <absolute path>`, with no
  `cd`, `~`, `$VAR` or `$(...)`; a message with `;`, `|`, `&` or a newline
  goes by `-F <file>`.

## 2 Only when asked

The pod runs only when the operator asks for one in so many words: "start a
pod for ...", "pod this", "a light pod to ...". Everything else, including
"go" or "do it" outside a pod, is ordinary work: do it directly, with no
spec, branch or record. When a request looks big enough for a pod, say so
in one line and start one only on the operator's word. Once asked for, a
change runs by this file until it is integrated or abandoned.

## 3 Sizes

Every change has a size, which sets how much process it runs. A size named
in the ask is the size; otherwise the spec author suggests one in Open
calls and the human confirms it.

| Size | When | Plan | Agents besides the lead | Reviews | Fix rounds |
|---|---|---|---|---|---|
| **light** (default) | one repo, a few requirements, a fault that would show early | none; the lead's brief is the plan | a builder, and a fresh reviewer who also runs verify; a test agent only for blind tests (§8) | one whole-change review, Critical and Important only | 2 |
| **full** | several repos, an interface or data-format change, or a fault that would be costly or show late | `plan.md` (§5) | builders per task, a test agent (blind tests, verify), a reviewer, a writer when users see the change | one per build task marked at risk, and the whole-change review | 3 |
| **spike** | building something throwaway is the fastest way to learn | none | one builder | none | none |

- No agent changes a size. An agent that sees a change outgrow it says so
  in one line to the lead, who tells the human. On the human's word the
  lead amends the spec's size line and records
  `size <old> -> <new> by <handle>`; the new size's steps are made from
  there, and work done stands.
- A spike never merges. Its output is a write-up in `notes/`; keeping any
  of it is a new change with its own spec.
- A change that needs "and also" is two changes.

**Independence.** The builder never reviews or verifies its own work. In a
light change the builder and the reviewer are two different fresh agents;
in a full change the spec author, builders, test agent and reviewer are all
different, and the planner may be the spec author. A different agent means
a fresh context started from a brief, never another agent's session. Every
role runs on Opus.

## 4 Stages and states

| Stage | Who | Writes | Done when | Gate |
|---|---|---|---|---|
| spec | spec author, with the human | `spec.md` | every requirement has a scenario | human approves; approval is the go |
| plan | full only: planner | `plan.md` | every requirement traces to a task, every at-risk requirement to a test | human skims only if they asked to |
| build | builders | code and unit tests on `change/<id>` | every build task is done (below) | none |
| verify | reviewer (light) or test agent (full) | evidence | the latest evidence is green (§8) and no Critical or Important finding is open | none |
| integrate | lead, with the human | merge, final report, archive | merged in `depends` order | human merges |

- Lead: dispatch nothing for a spec with no `approved:` line. Given "go" on
  one, say: `Not dispatched: the spec at changes/<id>/spec.md awaits approval.`
- A build task's done-when is its commands and their expected output only.
  The task is done once it has reported and its commits check out, and, if
  at risk, its `Review of T<n>` has closed. The whole-change review's
  findings on it come back as a fix round.
- A change's state is read from its records, never set by hand:

| State | Read from |
|---|---|
| proposed | `spec.md` without `approved:` |
| approved | `spec.md` has `approved:` |
| building | the ledger has a dispatch |
| verified | the latest evidence is green at the current branch heads and the whole-change review has no open Critical or Important finding |
| integrated | `spec.md` has `integrated:`; the folder is under `changes/archive/` |
| abandoned | `spec.md` has `abandoned:` with a reason |

## 5 Spec and plan

### Who writes the spec

By default the human's own session writes the spec and is the lead from
the go. In the CodeAgentSwarm app (§9) the human may ask for the spec
author in a tab of its own; the human talks to it first-hand and it records
`approved:` on the human's words. A spec written by a subagent or a mesh
agent, with the lead relaying, follows `MESH.md` "Relayed spec".

### Draw out intent

- Look before asking: read the code and earlier specs the request touches.
  Never ask what the project already answers.
- Play the request back in your own words, with any constraint, conflict or
  cheaper path you found.
- Ask one question per message, the one whose answer most changes what gets
  built, in plain words.
- Before writing up, give the two or three real ways to do it, their
  tradeoffs, and a recommendation.
- List every default you filled in under Open calls. "Just draft it" means
  draft now, defaults listed.

### Write the spec

Write `changes/<id>/spec.md` from the spec template; the id is verb-led
kebab-case (`add-vqls-backend`).

- Title `# <id>: <the intent in one sentence>`. Header lines `- size:`,
  `- owner:`, `- repos: [...]`, `- supersedes: []`; later
  `- approved: <handle> <UTC>`, `- integrated: <handle> <UTC>` or
  `- abandoned: <handle> <UTC> <reason>`.
- Sections: Why; Scope (In, Out); Requirements; Quality; Planning
  instructions (only if the human gave any); Approaches; Open calls. A light
  spec keeps Why, Requirements and Open calls, and the rest only when they
  carry something.

```markdown
### R1 VQLS linear solver option
The solver SHALL accept VQLS as its linear-solver backend.
- risk: at risk: a wrong solve shows only in the converged solution

#### R1.S1 Converges on the subsonic reference case
- GIVEN the quasi-1D nozzle reference case at nelem 5
- WHEN it is solved with the VQLS backend for 20 iterations
- THEN the L2 density error against the exact isentropic solution is below
  1e-3 (dimensionless, normalized by inlet density)
```

- One behavior per requirement, one SHALL or MUST, observable by someone who
  never saw the code. No class names or library choices.
- At least one scenario per requirement, covering error and edge cases, not
  only the happy path. Every number carries its unit, tolerance and the
  convention it depends on.
- Mark a requirement `- risk: at risk: <reason>` when a fault in it would be
  costly or show only late, else `- risk: low`; no risk line also means
  low. Only a value beginning `at risk` is at risk.
- Ids are local (`R1`, `R1.S1`) and qualified outside the spec
  (`add-vqls-backend/R1.S1`). Requirements of integrated specs this change
  alters go under `supersedes`.
- A fix that restores behavior an integrated spec already requires may cite
  that requirement instead of writing new ones.
- **Quality checks** (linter, type checker, a review) go in Quality, each
  with what is run and what passing means; verify runs them.
- **Planning instructions** record how the human wants the work run, one
  line each, `- P<n>: <instruction>`. Approving the spec approves them; the
  human may change one at any time, and tasks not yet dispatched follow it.

Ask the human to read Why and Scope, then Requirements, then Open calls:
would they be content if the pod built exactly this? Record
`- approved: <handle> <YYYY-MM-DDTHH:MMZ>` on their word, in any words. An
edit to Requirements after approval reopens approval for that edit only;
the lead holds the tasks that serve it and records
`approval reopened for <Rn>; held T<a>`.

### Plan (full only)

A light change has no `plan.md`: the lead writes its build brief straight
from the spec (§6). For a full change, the spec author writes
`changes/<id>/plan.md` from the plan template, or a fresh planner does when
the human asks. Write it for an engineer who has never seen the code. A plan
longer than the code it describes has written the code instead.

- If a requirement has no scenario, write no plan and return the spec:
  `No plan written: <Rn> has no scenario. Returned to the spec author.`
- Sections: goal and approach (two or three sentences); interface contract
  (the public surface tests drive); global constraints (planning
  instructions by id, units, tolerances, version floors); tasks; test map;
  dependency summary; self-review.
- A task entry:

  ```markdown
  ### T3 VQLS backend
  - role: build
  - repo: qutil
  - after: [T1]
  - serves: [R1]
  - risk: at risk: a wrong solve shows only in the converged solution
  - touches: qutil/linsolve/vqls.py, qutil/tests/test_vqls.py
  - done when: `pytest qutil/tests/test_vqls.py` passes at the branch head
  ```

  A build task is the smallest unit a reviewer could reject while
  approving its neighbor. One task touches one repo. Two tasks touching a
  common file never run at once.
- Test tasks: the blind-test task when §8 calls for one (`after: []`, so it
  starts at the go), and verify (after every build task). Review tasks: one
  per build task marked at risk, and the whole-change review. A doc task
  when a requirement changes how a user installs, configures or runs the
  project. The integrate task last.
- Test map: one row per scenario, `| Scenario | Test | Class | Expected (s) | Keep |`.
  A scenario checked by a build task's done-when has Test `T<n> done-when`.
  A light change's blind-test brief (`test-brief.md`) holds a `## Test map`
  with these columns, and its Keep decides which blind tests are kept.
- Self-review: every requirement maps to a task and every scenario to a
  test; no step says "TBD" or "add tests"; names and types agree across
  tasks; every planning instruction is honored.

## 6 Build

**Lead.** Write each build brief at `changes/<id>/tasks/T<n>-brief.md` from
the brief template. A brief is self-contained: it quotes the requirements
and scenarios the task serves, the plan entry if there is a plan, the
interfaces it touches, the standards that bear on it (§11), any ruling that
bears on it, the base commit by sha, and where the result goes. An agent
reads its brief, its role definition and the code, and opens the spec or
this file only for a question the brief leaves open. In a light change the
one brief is the plan: it holds the done-when and the checks verify will
run. At the dispatch of a local task that writes or runs code (build, doc,
test, a review that verifies), give it a detached worktree of its own from
a fresh `origin/change/<id>`, at `<pods folder>/<id>-T<n>`, a folder on the
node's git-gate allowlist for pod checkouts (`~/proj/src/pods` where
agent-mesh set the node up; check with
`access.sh --space <checkout> --write-code --repo <worktree>`). The task
works and commits only there and pushes `HEAD:refs/heads/change/<id>`; a
verifier's base run checks out the base there, detached. No task switches
the branch of the operator's clone or writes files in it. The brief says to
run the suite against the worktree and check the package imports from it
(print its `__file__`): a venv in the main clone with an editable install
imports the main clone's code.

**Builder.**

- If the brief leaves something open whose answer changes the result,
  return NEEDS_CONTEXT with the question rather than guess.
- Work test first: failing test, watch it fail, minimal code, watch it
  pass. Run the repo's unit suite once before reporting. In a repo with no
  unit suite, a done-when check is one command with expected output, red at
  base and green at the head.
- Commit only your task's files, by path, to `change/<id>`, with trailers
  `Change: <id>` and `Task: T<n>`. Before pushing, rebase only your own
  unpushed commits onto `origin/change/<id>`; never rebase a pushed
  commit. A rebase conflict means the plan's independence claim was wrong:
  stop and report BLOCKED.
- Never edit a project-level test or the spec. If you believe one is
  wrong, report DONE_WITH_CONCERNS with
  `Disputed test: <test>; spec clause: <clause>`.
- In a change with a doc task, write only reference docs (docstrings, API
  docs, `--help`); otherwise update the docs your change touches.
- You may suggest a test in your report, as `T<n>.TS<k>`: the requirement
  at risk, the input and the failure you expect, with no value the code
  computed. The lead sends it to the test agent only when it covers a risk
  no planned test covers, and otherwise to the reviewer.
- Report from the report template at `changes/<id>/tasks/T<n>-report.md`,
  with a status of DONE, DONE_WITH_CONCERNS, BLOCKED or NEEDS_CONTEXT.

**Lead.** A report is a claim; commits and output are evidence. Check the
commits exist and the output is there, then record
`T<n> <status>, <repo> <sha7>..<sha7>, unit <p>/<n> pass`.

**Writer** (full change with a user-visible requirement). A fresh agent
that wrote none of the code brings the user manual, install instructions
and README guide sections in line with the spec, from the spec and the code
at the branch head, never the builders' reports. It lists the docs it found,
edits only the sections the change touches in the existing voice, and
reports a missing manual rather than creating one unless the human asked.
Its tone rules are in `agents/swe-doc.md`.

## 7 Review and the fix loop

**Reviewer.** You are a fresh agent. You get the briefs, the reports and
the diffs from base to head of what you review, never a builder's session.
Write `changes/<id>/tasks/T<n>-review.md` from the review template.

- Check spec compliance (missing, extra, misread) and quality (structure,
  error handling, whether the tests check real behavior), against the
  space's standards. Check that each scenario of a requirement not given a
  blind test is exercised by a builder's test; where one is not, that is an
  Important finding.
- Mark each finding Critical, Important or Minor with
  `<repo>/<path>:<line>`. In a light change report Critical and Important
  only.
- Trust the diff over the report. Change nothing you review.
- The whole-change review also reads the spec, every repo's diff, the
  latest evidence and the ledger's rulings, and checks completeness,
  correctness and coherence; in a change with a doc task, the docs too.

**Fix loop.** Only Critical and Important findings start a fix round, and a
round carries only those. Each round goes to a fresh agent of the same
role, briefed with the findings, and ends with a review of the fix diff
only; in a light change that reviewer also runs verify at the new heads,
its brief holding the `## Verify` section. The cap is the size's (§3).
Lead: record `T<n> fix round <r>/<cap>: <a> addressed, <o> open, <sha7>..<sha7>`.
At the cap, take each open Critical or Important finding to the human:
another round, park it on their word (§12), or back to the spec, since
needing more rounds than the cap means the spec was not understood. Never
park one yourself; with no operator present the task is held. Minor
findings in a full change are fixed in one batch with the whole-change fix
round when there is one, else parked by one ruling.

## 8 Tests and verify

### Which requirements get blind tests

Blind project-level tests, written by a test agent from the spec alone,
are for one kind of requirement: one marked at risk whose expected result
can be derived without the code. That is a number or a physical behavior
(an analytic or manufactured solution, a published reference value, a
conservation law, a convergence order), or the observable behavior of a
script or program on fixed inputs (exit status, output, files written).

Everything else gets no blind test: it is covered by the builder's unit
tests, which the reviewer checks against the scenarios, and by verify
rerunning them. Never write a test that checks the wording of a document or
a rule; it breaks on every rewording and finds no fault.

**Test agent writing blind tests.** Read the spec, the interface contract
and the standards; never implementation bodies, diffs or builder reports.
Once code exists you may use its public surface (`--help`, signatures).

- At least one test per scenario of your task, named with its id
  (`test_R1_S1_converges_subsonic`).
- Expected values come from outside the code: literals, hand-checked
  fixtures, analytic or manufactured solutions, published references.
- Test through the public surface against the real system; mock only what
  is slow or external.
- Each test declares `class:` (script, agent or live), `expected_s:` and
  `deliverables: [<repo>:<path>, ...]`, the files it reads.
- Put tests in `changes/<id>/tests/`. Run each at the base first: a test of
  new behavior must fail there for the stated reason; record
  `T<n> at base: <test> fail (<reason>)`. One that passes at base goes back
  to you.

### Cost classes and expensive runs

`script` starts no agent session; `agent` starts one; `live` drives an
interactive session or a running node. A test with no `class:` is live.

- Plan an agent-class or live-class test only to reproduce a reported
  defect and confirm its fix, or where no script-class check can show the
  behavior. These harnesses are fragile; prefer a script check whenever
  one can show it.
- The plan, or a light change's brief, lists each such run with its caps,
  expected wall time in s and spend in USD where known. The lead asks the
  operator before any run not listed, or one that would pass twice its
  estimate, and records `ask: <handle> before T<n>: <run>; <reason>`. The
  solver fence and budget policy of the operator's guidance bind every
  run; a check over 60 s by its own expected time is heavy.
- A run that starts an agent session and has not reached the test's first
  step 120 s after launch is aborted as `harness-error`. After a second
  harness error in one task, stop and report BLOCKED.

### Verify

The verifier (the reviewer in a light change, a test agent in a full one)
runs, at the current branch heads and in the environment class the task
names:

- the change's blind tests and the done-when checks the brief or test map
  names;
- the regression tests the selection picks (below);
- each affected repo's unit suite, at the heads and at the base, the
  base being `git merge-base origin/<default> <head>` (the go line's sha
  until §10 step 1 merges the default branch in). A base run is reused
  while that base is unchanged: `at_base_from:` names the record whose
  base run is used, or `this`;
- every check in the spec's Quality section.

Write `changes/<id>/evidence/<YYYYMMDDTHHMMZ>.md` from the evidence
template, named by the UTC minute the run starts, or the next free minute
if that file exists; the latest evidence is the newest id. It gives the
commit set and a result for every scenario, unit suite, quality check and
regression test. Failure summaries go in the body; logs only as pointers,
never machine paths.

**Selection.** By default verify is targeted: it runs each script-class
regression test whose `deliverables` the change's diff touches, and each
agent or live test the plan names. A full regression runs only on the
operator's word. Record `selection: targeted|full` and `touched:`.

**Results and the green rule.** A result is `pass`, `fail`,
`not-run (cap <n> s)`, `harness-error`, `not-selected` or
`superseded by <scenario>`. A unit suite is `pass` when no test that passed
at the base fails at the head; a test failing at both is listed under
`at_base_fail` and bars nothing. The evidence is green when every result is
a pass, except a regression test that targeted selection did not pick, or
one the spec supersedes whose replacement passed in the same record.

**Routing a failure.** Lead:

| Failure | Goes to |
|---|---|
| test agrees with the spec, code does not | the builder, as a fix round |
| a builder disputes the test | the test agent, who re-derives the expectation from the spec |
| spec ambiguous, intent settles it | you, as a ruling |
| spec ambiguous or wrong | the human, as a proposed spec edit |
| flaky, environmental, harness error | the test agent, debugging per §12 |

In a light change, a failure for the test agent goes to a fresh one,
dispatched for that failure alone.

## 9 Running pod members

Dispatch every task from its brief. Record each dispatch as
`dispatch T<n> -> <role> (local, <env class>)[, base <repo> <sha7>]`.

- **Ordering.** Dispatch a task once every task in its `after` list is
  done (§4), so independent tasks run in parallel.
- **Local subagent.** Start a fresh background subagent of type
  `swe-<role>`, its prompt holding the brief's space-relative path and the
  checkout paths. It writes its outputs at their final space-relative paths.
- **Visible sessions.** Only where the operator's guidance asks for tabs on
  this node and the CodeAgentSwarm app is active (CAS: its `check_active`
  returns `active: true`), each member runs as a visible session instead,
  one tab per task, opened with `spawn_session` after its dispatch line is
  filed, titled `[swe.<role>] <id> T<n>`, on Opus; the member keeps that
  title. Its prompt holds the role definition's path, the brief's path, the
  checkout paths and the role file's `## Never` section quoted verbatim, as
  a tab enforces none of a role's limits. Members open in the CAS project
  `proj:<name>` for the space, path its checkout, made on first use in a
  colour unlike every other project's. When tabs are asked for but can't
  open (CAS's worktree setting on, a spawn that fails), hold and tell the
  human; never fall back to subagents. At each dispatch to a tab, start a
  Monitor on the record path you wait for. A member writes its record there
  as its last step, then closes its own tab unless the human has written to
  it; that record, not a transcript, is how you learn it is done. Close any
  member tab you find done and still open. A fix round opens a new tab of
  the same role. The operator's guidance wins where it says otherwise.
- **On the mesh.** A role the placement puts on an environment class runs
  as a mesh task by `MESH.md`.
- **Lanes.** File only what the task's role writes:

| Role | Writes | Never |
|---|---|---|
| human | approvals, merges | needs a command |
| spec | `spec.md` | code or tests |
| plan | `plan.md` | the spec, code or tests |
| lead | ledger, briefs, rulings, final report, the go's branches, the spec's `approved:`, `size:`, `integrated:` and `abandoned:` lines, a spike's write-up in `notes/` | code, tests, or the rest of the spec |
| build | code, unit tests, shipped docs on `change/<id>` | project-level tests, the spec, a branch, a review of its own work |
| test | project-level tests, evidence | code, the spec; reads no implementation while writing blind tests |
| review | review records, and evidence when it verifies | changes to what it reviews |
| doc | user-facing docs on `change/<id>` | code, tests, the spec |

Refuse to file anything outside a role's lane and record
`refused <space path>: lane`.

## 10 Integrate

You are the lead, with the human.

1. **Fresh evidence.** If a repo's default branch moved since its base
   (§8), a build task merges it into `change/<id>` and pushes, a
   fast-forward; never rebase a pushed branch. On a conflict it aborts and reports BLOCKED naming the
   files, for the human. If a branch or `tests/` changed since the latest
   evidence, verify runs again before any merge.
2. **Reconcile.** The spec must describe what the code does. If the code
   drifted, fix the code; if the spec was wrong and the human agrees, amend
   it with approval.
3. **Final report**, in chat and at `changes/<id>/report.md` from the
   final-report template.
4. **Merge** only on the human's word: merge each branch in `depends` order
   and delete it, open a pull request, or keep the branch.
5. **Update**, after the merge, in one space commit through the librarian's
   integrate mode: move the change's kept tests (Keep, from `plan.md` or a
   light change's test brief) with their fixtures into `tests/<id>/`; move
   the tests a superseded requirement owned into the change's archive
   folder under `superseded-tests/`; mark `integrated:` on the spec; move
   the folder to `changes/archive/<yyyy-mm-dd>-<id>/`.
6. **Prune** what can be regenerated, and remove each worktree made for the
   change's tasks (`git -C <node clone> worktree remove <worktree>`), as
   also when a change is abandoned.

## 11 The Project Space

```
<project>-space/
  space.yaml    memory-space manifest
  pod.yaml      repos, merge order, placement
  AGENTS.md     read order for anyone arriving cold
  standards.md  the standards the work meets
  STATUS.md     generated (§14)
  tests/        regression suite: kept tests of integrated specs
  changes/<id>/ spec.md plan.md ledger.md report.md
                tasks/ (briefs, reports, reviews) tests/ evidence/
  changes/archive/<yyyy-mm-dd>-<id>/
  decisions/  handoffs/  notes/  lore/
```

**Standards.** At setup, or at the first pod in a space whose
`standards.md` has no `- surveyed:` line, find the standards the work is
held to: the operator's loaded guidance, and each code repo's instruction,
contributor, linter, formatter and test-runner files. Record each as `S<n>`,
by reference when it lives in a repo or at a URL, verbatim when it lives
only in the operator's guidance. Where an area has none, suggest its
prevailing community standard (PEP 8 for Python) as `default, unconfirmed`.
Add `- surveyed: <handle> <UTC>`. Briefs quote the entries that bear on the
task; reviewers cite them.

**Access.** The pod writes `change/<id>` branches in the code repos and the
space's `main`, nothing else: no commit to a code repo's `main`, no
force-push, no merge without the human's word. Ask once, at setup or at the
first pod in a space with no `decisions/*-pod-access.md`: "The pod will
create and push `change/<id>` branches in <repos> and commit its records to
this space. OK?" On yes, file the grant from the grant template; a repo
added to `pod.yaml` later needs a new grant. Before the first write on a
node, run `access.sh --space <checkout>` (`--write-code --repo <checkout>`,
`--write-space`); when a check fails, tell the human each missing line and
its fix, and give them the commands instead of writing.

**Writers.** Every commit to the space after its seed goes through its
librarian: agent-mesh's `space-librarian` skill, which checks each record's
header profile, references and id, and commits one record at a time.
Without a mesh, your session runs that skill itself. Records use the
shareable profile: actors are handles or `<handle>/<role>`, machines are
environment classes, paths are space-relative or URLs; never a hostname,
agent id, home path or credential name.

**The ledger,** `changes/<id>/ledger.md`, is the change's log, one event
per line as `<YYYY-MM-DDTHH:MMZ> <event>`, append only. It is what lets
anyone resume after a context loss; trust it and the git logs over memory.
Record approvals, the go, dispatches, results, reviews, fix rounds, asks,
rulings, size changes and the merge, every event in its form in the ledger
template; none is free-form.

**Arriving cold.** Read `AGENTS.md`, then `STATUS.md`, then the ledgers.
Answer "where are we?" from those records.

## 12 When things go wrong

- **Debugging.** Reproduce, read the whole error, check what changed. Test
  one hypothesis with the smallest change. After three failed fixes, stop:
  the design is the likelier problem; take it to the human.
- **Disagreeing with a review.** Check the finding against the code. Push
  back with reasons when it is wrong or unneeded. Never agree just to be
  agreeable.
- **Changing course.** Same intent, refined: edit the spec, approval
  reopens for the edit. Narrower scope: integrate what is done, open a new
  change for the rest. Intent changed: a new change, the old one marked
  abandoned.
- **Rulings.** When the spec supports an answer, decide and go on, and
  record `Ruling: <what>; <why>; <cost if wrong>`. A ruling is a decision
  that changes what gets built or parks a finding. Reading this file's
  wording is not a ruling; don't record one for it. A parking ruling
  closes a Critical or Important finding only when it ends
  `on <handle>'s word` (§7); one written before 2026-12-20 keeps its old
  meaning.
- **Stop and ask** only for: an irreversible or destructive action; a
  security-sensitive one; an effect outside the change's branches and
  folder (merging, pushing a shared branch, spending money or a shared
  allocation); a test run that needs an ask (§8); a question only the human
  can answer that changes what gets built.
- **No operator present.** Don't make the human's calls for them. Hold the
  tasks that wait on an approval, an ask or a merge, and carry on with the
  rest.
- **Stalled changes.** Whenever someone asks where things stand, report as
  stalled each open change whose newest ledger event, `stalled ask` lines
  skipped (with none, the spec's last commit), is 14 days or more before
  now. Unless a `stalled ask` line is under 14 days old, ask the human
  whether to finish, merge or abandon it, and file one through the
  librarian.
- **Handoff.** At a stage boundary, write `handoffs/<utc>-<id>.md` from the
  handoff template. The receiver reruns the latest verify before building
  on it.

## 13 Talking to the pod

There are no commands; these are examples.

| The human says | What happens |
|---|---|
| "Fix the typo in the README" / "Why does the solver diverge?" | No pod: ordinary work (§2) |
| "Start a pod: the nozzle solver should take a VQLS backend" | The spec author reads the code, plays the request back, asks the one question that matters most |
| "Just draft it" / "Approved" | Draft with defaults listed / approval recorded, and the go |
| "Show me the plan first" | A full change waits for the human's skim before dispatch |
| "Where are we?" | Status from the records |
| "Run the tests on the Linux server" | Verify runs as a mesh task on `linux-server` (`MESH.md`) |
| "Merge it" / "Hand this to `<handle>`" / "Throw it away" | Integrate / a handoff / confirm, then mark abandoned |

Answer in plain words, one question at a time, with full paths to anything
worth opening and every load-bearing fact in the final message.

## 14 Status view

`STATUS.md` is generated by the `swe-pod` skill whenever the lead files a
record, never edited by hand; from unchanged records it gives the same
text. Per open change: state, owner, approvals, each repo's branch head,
each task with role, where it runs, state and latest result, the latest
evidence, and open findings by severity; no stalled flag (§12). Task
states are waiting, ready, dispatched, done and blocked.
