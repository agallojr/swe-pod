# SWE Pod process

The SWE Pod process, written as instructions to the agent doing the work.
Each rule names the role it binds; "you" means the role a section
addresses. The human needs no command (§13).

The pod is defined in three places, each said once:

- **The process**: this file, and `MESH.md` beside it when roles run on
  the agent mesh. A Project Space keeps no copy and pins no version: every
  space follows the swe-pod checkout installed on the node.
- **The roles**: `agents/swe-<role>.md`, what each role reads, does, never
  does and returns. They cite this file as `PROCESS.md §<n>`.
- **The docs**: `docs/<doc>.md`, one definition per doc, giving its path,
  its form, who writes it and who reads it. This file and the roles name a
  doc by its name only:

| Doc | Definition | What it is |
|---|---|---|
| the spec | `docs/spec.md` | why, and an enumeration of requirements with scenarios |
| the design | `docs/design.md` | approaches, the one picked, the interface tests drive; optional in a light change |
| the plan | `docs/plan.md` | the tasks, and the progress of every one |
| the test plan | `docs/test-plan.md` | an enumeration, one row per scenario of the spec |
| the code | `docs/code.md` | the deliverable |
| the standards | `docs/standards.md` | what the work is held to, which source wins, when it went stale; swe-pod's product standards |
| the tests | `docs/test-code.md` | unit tests and blind tests; code |
| the review | `docs/review.md` | a reviewer's findings, and verify's results |
| the user docs | `docs/document.md` | anything a user reads; unspecified here |

The operator's guidance binds every role. Its standards reach the work
through the space's standards (the standards' definition), beside each
repo's own config and swe-pod's product standards; its limits (the git
gate, the solver-run fence, the budget policy) bind every session
directly. Docs filed under an earlier version of this file are never
edited.

## 1 Shape of a project

A project is one Project Space plus the code repos it names (§11). The
code, the unit tests and the user docs live in the code repos, on
`change/<id>` until merged; every other doc, and the blind tests, live in
the Project Space; mesh task messages and agent ids live in the mesh bus,
never the space. Never commit a space doc or a blind test to a code repo.

### pod.yaml

```yaml
pod: 1
project: fvm-vqls
repos:
  qutil: {remote: "<url>"}
  fvm:   {remote: "<url>", branch: develop}
depends: {fvm: [qutil]}      # merge order: qutil before fvm
placement:                   # optional; see MESH.md. Absent: every role local
  review: linux-server
```

- `repos:` names each code repo's remote and, when it is not `main`, its
  default branch.
- `depends:` is the merge order (§10).

### Branches

- The Project Space has one branch, `main`. Work in flight is kept apart by
  folder, one per change.
- Lead: at the go, in each code repo the spec names, and only those, create
  one branch `change/<id>` from the head of that repo's default branch and
  push it, then record the go in the plan with the base of each. Without
  the space's access grant (§11), give the human the two commands instead
  and wait:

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
spec, branch or doc. When a request looks big enough for a pod, say so in
one line and start one only on the operator's word. Once asked for, a
change runs by this file until it is integrated or abandoned.

## 3 Sizes

Every change has a size, which sets how much process it runs. A size named
in the ask is the size; otherwise the spec author suggests one in the
spec's Open calls and the human confirms it.

| Size | When | Docs besides the spec and plan | Agents besides the lead | Reviews | Fix rounds |
|---|---|---|---|---|---|
| **light** (default) | one repo, a few requirements, a fault that would show early | test plan; design only with blind tests or when asked | a builder, a fresh reviewer who also runs verify, a test agent only for blind tests (§8) | the whole-change review, Critical and Important only | 2 |
| **full** | several repos, an interface or data-format change, or a fault that would be costly or show late | design, test plan | builders per task, a test agent for blind tests, reviewers, a writer when users see the change | one per build task at risk, and the whole-change review | 3 |
| **spike** | building something throwaway is the fastest way to learn | none | one builder | none | none |

- No agent changes a size. An agent that sees a change outgrow it says so
  in one line to the lead, who tells the human. On the human's word the
  lead amends the spec's size and records it in the plan; the new size's
  steps are made from there, and work done stands.
- A spike never merges. Its output is a write-up, a note in the space's
  `notes/`; keeping any of it is a new change with its own spec. Once the
  note is filed the lead marks the spec abandoned as a spike and asks the
  human once whether to delete its branch.
- A change that needs "and also" is two changes.

**Independence.** The builder never reviews or verifies its own work. In a
light change the builder and the reviewer are two different fresh agents;
in a full change the spec author, builders, test agent and reviewer are all
different, and the planner may be the spec author. A different agent means
a fresh context started from the plan, never another agent's session.
The lead is the human's own session by default and, in a light change or
a spike, also writes the plan; in a session that wrote the spec it is the
spec author too. It writes no code, tests or reviews, so it is never the
builder or reviewer of the work it rules on. Every role runs on Opus.

**Role names.** Each role has one name, used everywhere: spec author
(`swe.spec`), planner (`swe.plan`), lead (`swe.lead`), builder
(`swe.build`), test agent (`swe.test`), reviewer (`swe.review`) and
writer (`swe.doc`). A plan's `role:` and a Progress line give the word
after `swe.`.

## 4 Stages and states

| Stage | Who | Writes | Done when | Gate |
|---|---|---|---|---|
| spec | spec author, with the human | the spec; in a full change the design | every requirement has a scenario; a spike: its Question is stated | human approves; approval is the go |
| plan | full: spec author or planner; else the lead at the go | the plan's Tasks, the test plan | every requirement traces to a task, every scenario to a test plan row | human skims only if they asked to |
| build | builders, test agent, writer | code, tests, user docs | every build, test and doc task is done (the plan, "Task states") | none |
| verify | the whole-change reviewer | a review with verify's results | verify is green (§8) and no Critical or Important finding is open | none |
| integrate | lead, with the human | the merge, the plan's Outcome | merged in `depends` order | human merges |

- Lead: dispatch nothing for a spec that is not approved. Given "go" on
  one, say: `Not dispatched: the spec at <its path> awaits approval.`
- Lead: at each go, before dispatching any task, survey the space's
  standards when they are missing or unfilled, else check them for
  sources that moved (the standards' definition, "The survey" and "At the
  go"). While an entry is reported stale or unchecked, dispatch nothing
  until the human says to refresh it or go on.
- A change's state is read from its docs, never set by hand:

| State | Read from |
|---|---|
| proposed | the spec is not approved |
| approved | the spec is approved |
| building | the plan's Progress has a dispatch |
| verified | the newest whole-change review is `pass`, its verify is green at the current branch heads, and no review has an open Critical or Important finding |
| integrated | the spec is integrated and the change's folder is archived |
| abandoned | the spec is abandoned, with a reason |

## 5 Spec, design and plan

### Who writes the spec

By default the human's own session writes the spec and is the lead from
the go. In the CodeAgentSwarm app (§9) the human may ask for the spec
author in a tab of its own; the human talks to it first-hand and it records
approval on the human's words. A spec written by a subagent or a mesh
agent, with the lead relaying, follows `MESH.md` "Relayed spec".

### Draw out intent

- Look before asking: read the code and earlier specs the request touches.
  Never ask what the project already answers.
- Play the request back in your own words, with any constraint, conflict or
  cheaper path you found.
- Ask one question per message, the one whose answer most changes what gets
  built, in plain words.
- Before writing up, give the two or three real ways to do it, their
  tradeoffs, and a recommendation; they go in the design.
- List every default you filled in under the spec's Open calls. "Just
  draft it" means draft now, defaults listed.

### Write the spec and design

Write the spec by its definition: requirements, each with scenarios, the
quality checks verify runs, and the human's planning instructions. Write
the design where the size calls for one (§3). Where the change takes up
issues from the space's `issues/` (§11), the spec lists them (`issues:`),
and each gets the change's id in its `change:`.

Ask the human to read Why and Scope, then Requirements, then Open calls:
would they be content if the pod built exactly this? Record approval on
their word, in any words. An edit to Requirements after approval reopens
approval for that edit only; the lead holds the tasks that serve it and
records the reopening in the plan.

### Plan and test plan

Write the plan's Tasks and the test plan by their definitions, for an
engineer who has never seen the code. In a full change the spec author
writes them, or a fresh planner when the human asks; in a light change or
a spike, the lead at the go. A spike's plan has its one build task, which
serves the spec's Question, and no test plan. If a requirement has no
scenario, write no plan and return the spec:
`No plan written: R<n> has no scenario. Returned to the spec author.`

## 6 Build

**Lead.** A member starts from its task in the plan. Its prompt names the
role definition, the plan and the task id, the round, and the checkouts;
the member reads its role definition, its task, the spec, the design, the
test plan, the space's standards, the rulings in the plan's Progress, and
the code, and opens this file where its role file cites it or for a
question those leave open. At each dispatch of a local build, doc, test
or review task, give it a new
detached worktree `<wt>` from a fresh `origin/change/<id>`, at
`<pods folder>/<id>-T<n>-<UTC of dispatch>`, and record the dispatch with
the sha it starts from. `new-space.sh --pods <path>` makes the pods folder
(default `~/pods`) and puts it on the git gate's allowlist; check with
`access.sh --space <checkout> --write-code --repo <wt>`. The task works and
commits only there, every git command `git -C <wt>`, and pushes
`HEAD:refs/heads/change/<id>`; a base run checks out the base there,
detached. No task switches the branch of the operator's clone or writes
files in it.

**Builder.**

- If your task leaves something open whose answer changes the result,
  return NEEDS_CONTEXT with the question rather than guess.
- Work test first: failing test, watch it fail, minimal code, watch it
  pass, meeting the standards that bear on your repo; where two disagree,
  the higher level wins (the standards' definition). Before the red run,
  check (print `__file__`) that the package imports from `<wt>`, not from
  an editable install in the main clone's venv. Run the repo's unit suite
  once before reporting. In a repo with no unit suite, a done-when check
  is one command with expected output, red at base and green at the head.
- Commit only your task's files, by path, to `change/<id>`, with the
  code's trailers. Before pushing, rebase only your own unpushed commits
  onto `origin/change/<id>`; never rebase a pushed commit. A rebase
  conflict means the plan's independence claim was wrong: stop and report
  BLOCKED.
- Never edit a blind test, the spec, the design or the test plan. If you
  believe one is wrong, report DONE_WITH_CONCERNS with a disputed-test
  line.
- In a change with a doc task, write only reference docs; otherwise update
  the user docs your change touches.
- You may suggest a test, `T<n>.TS<k>`: the requirement at risk, the input
  and the failure you expect, with no value the code computed. The lead
  sends it to the test agent only when it covers a risk no planned test
  covers, and otherwise to the reviewer.
- A standard you think is missing goes in a concern line; only the
  human's word adds one (the standards' definition, "Amendments").
- Report by returning your plan lines (§9, Lines): a status of DONE,
  DONE_WITH_CONCERNS, BLOCKED or NEEDS_CONTEXT, with your commit range and
  unit count, and any concerns, disputes and suggestions.

**Lead.** A status line is a claim; commits and output are evidence. Check
the commits exist on the remote's `change/<id>` with both trailers, else
send the task back.

**Writer** (full change with a user-visible requirement). A fresh agent
that wrote none of the code brings the user docs in line with the spec,
from the spec and the code at the branch head, never the builders' lines.

## 7 Review and the fix loop

**Reviewer.** You are a fresh agent. You get the plan, the diffs from base
to head of what you review, and the docs of the change, never a builder's
session, and read them in your worktree (§6). Write a review by its
definition, covering every point your role definition lists. Trust the
diff over a status line. Change nothing you review. A review of a build
task covers its diff; the whole-change review covers the whole change and
runs verify (§8). Ruling stays with the lead.

**Fix loop.** Only Critical and Important findings start a fix round, and a
round carries only those. Each round goes to a fresh agent of the same
role, its prompt naming the review, and ends with a fresh review of the fix
diff only; a round answering the whole-change review ends with one that
also runs verify at the new heads. The cap is the size's (§3). At the cap,
take each open Critical or Important finding to the human: another round,
park it on their word (§12), or back to the spec, since needing more
rounds than the cap means the spec was not understood. Never park one
yourself; with no operator present the task is held. Minor findings in a
full change are fixed in one batch with the whole-change fix round when
there is one, else parked by one ruling.

## 8 Tests and verify

### Which requirements get blind tests

Blind tests, written by a test agent from the spec alone, are for one kind
of requirement: one marked at risk whose expected result can be derived
without the code. That is a number or a physical behavior (an analytic or
manufactured solution, a published reference value, a conservation law, a
convergence order), or the observable behavior of a script or program on
fixed inputs (exit status, output, files written).

Everything else gets no blind test: it is covered by the builder's unit
tests, which the reviewer checks against the test plan, and by verify
rerunning them. Never write a test that checks the wording of a document or
a rule; it breaks on every rewording and finds no fault.

**Test agent writing blind tests.** Your only task; stay blind: read the
spec, the design's Interface, the test plan, the standards and your own
task; never the rest of the plan, implementation bodies or diffs. Once
code exists you may use its public surface (`--help`, signatures).

- At least one test per scenario the test plan gives a blind test, named
  as the tests' definition says.
- Expected values come from outside the code: literals, hand-checked
  fixtures, analytic or manufactured solutions, published references.
- Test through the public surface against the real system; mock only what
  is slow or external.
- Run each at the base first: a test of new behavior must fail there for
  the stated reason; record it in your plan lines. One that passes at
  base goes back to you.

### Cost classes and expensive runs

The test plan gives each check a class: `script`, `agent` or `live`.

- Plan an agent-class or live-class test only to reproduce a reported
  defect and confirm its fix, or where no script-class check can show the
  behavior.
- The test plan lists each such run with its caps, expected wall time in s
  and spend in USD where known. The lead asks the operator before any run
  not listed, or one that would pass twice its estimate, and records the
  ask in the plan. The solver fence and budget policy of the operator's
  guidance bind every run; a check over 60 s is heavy and runs under its
  test plan caps.
- A run that starts an agent session and has not reached the test's first
  step 120 s after launch is aborted as `harness-error`. After a second
  harness error in one task, stop and report BLOCKED.

### Verify

Only the whole-change reviewer, or a fix round's reviewer answering it
(§7), verifies, in every size. It runs, at the current branch heads and in
the environment class its task names:

- the change's blind tests and the done-when checks the test plan names;
- the regression tests the selection picks (below);
- each affected repo's unit suite, at the heads and at the base, the base
  being `git merge-base origin/<default> <head>` (the go's sha until §10
  step 1 merges the default branch in). A base run is reused from an
  earlier review while that base is unchanged;
- every quality check in the spec, and each standards entry's check that
  applies to a repo the spec names (the standards' definition, "Checks").

It gives the commit set and a result for every scenario, unit suite,
quality check, suggestion test and regression test in its review.

**Selection.** By default verify is targeted: it runs each script-class
regression test whose test plan Reads the change's diff touches, and each
agent or live test the test plan names. A full regression runs only on the
operator's word.

**Green.** A unit suite passes when no test that passed at the base fails
at the head; a test failing at both is listed as failing at base and bars
nothing. Verify is green when every result is a pass, except a regression
test that targeted selection did not pick, one the spec supersedes whose
replacement passed in the same review, or a standards check that applies
to no repo the spec names.

**Routing a failure.** Lead:

| Failure | Goes to |
|---|---|
| test agrees with the spec, code does not | the builder, as a fix round |
| a builder disputes the test | the test agent, who re-derives the expectation from the spec |
| spec ambiguous, intent settles it | you, as a ruling |
| spec ambiguous or wrong | the human, as a proposed spec edit |
| flaky, environmental, harness error | the test agent for a blind test, else a fresh reviewer, debugging per §12 |

In a light change, a failure for the test agent goes to a fresh one, for
that failure alone.

## 9 Running pod members

Dispatch every task from the plan, recording each dispatch in its
Progress. Pod roles are `swe.<role>`; a task's `role:`, a placement key and
a Progress line give the `<role>` word alone.

- **Ordering.** Dispatch a task once it is ready (the plan, "Task states"),
  so independent tasks run in parallel.
- **Waits.** Every dispatch arms one wait that wakes you, unprompted,
  within 5 min of its result landing: a subagent's completion notice; for
  a tab, a Monitor, re-armed until it fires, on the task's lines file (a
  planner's: on the plan's path); for a mesh task, `MESH.md §2`, Wait.
  Never act on an earlier round's.
- **Lines.** No member writes the Progress. Each local task's prompt names
  its lines file, `<worktree>.lines` beside the worktree made for that
  dispatch; the member writes its plan lines there, each
  `- <UTC> <event>`, whole, as its last step. You append them to the
  plan's Progress as written, file the plan, and delete the lines file. A
  mesh member returns them in its result. A planner or spec author has no
  worktree and no lines file; it writes its docs at their paths.
- **Local subagent.** Start a fresh background subagent of type
  `swe-<role>`. It writes its docs at their paths and its lines file.
- **Visible sessions.** Only where the operator's guidance asks for tabs on
  this node and the CodeAgentSwarm app is active (CAS `check_active`
  gives `active: true`), each member runs as a visible session instead,
  one tab per task and round, opened with `spawn_session` after its
  dispatch is recorded, titled `[swe.<role>] <id> T<n>`, a title it keeps.
  Its prompt holds the role definition's path and the role file's
  `## Never` section quoted verbatim, as a tab enforces none of a role's
  limits. Members open in the CAS project `proj:<name>`, path the space
  checkout. When tabs are asked for but can't open (CAS's worktree setting
  on, a spawn that fails), hold and tell the human; never fall back to
  subagents. A member writes its lines file last, then closes its own tab
  unless the human has written to it; you learn it is done from its lines
  file, never a transcript, and close any member tab found done. The operator's
  guidance wins where it says otherwise.
- **On the mesh.** A role the placement puts on an environment class runs
  as a mesh task by `MESH.md`.
- **Lanes.** A role writes only the docs whose definition names it, and
  its own task's lines file. The lead files nothing else and records a
  refusal for anything outside a lane.

## 10 Integrate

You are the lead, with the human.

1. **Fresh verify.** If a repo's default branch moved since its base (§8),
   a build task merges it into `change/<id>` and pushes, a fast-forward;
   never rebase a pushed branch. On a conflict it aborts and reports
   BLOCKED naming the files, for the human. If a branch or a blind test
   changed since the newest verify, verify runs again before any merge.
2. **Reconcile.** The spec must describe what the code does. If the code
   drifted, fix the code; if the spec was wrong and the human agrees, amend
   it with approval.
3. **Outcome**, in chat and in the plan.
4. **Merge** only on the human's word, in `depends` order: after step 1
   each branch descends from its default, so
   `git -C <clone> push origin <head sha>:refs/heads/<default>`, a
   fast-forward that writes nothing in the clone, then
   `git -C <clone> push origin --delete change/<id>`. Or open a pull
   request, or keep the branch. The lead's git rules allow these, the bus
   pull and fetch of `MESH.md`, and every command `space-librarian` runs.
5. **Update**, after the merge, in one space commit through the librarian's
   integrate mode: move the kept blind tests with their fixtures into the
   regression suite and their rows into its test plan; move the tests a
   superseded requirement owned into the change's archive folder under
   `superseded-tests/`; mark the spec integrated; archive the change's
   folder as `changes/archive/<yyyy-mm-dd>-<id>/`. In the same commit,
   close each issue the spec's `issues:` lists, and any other the change
   satisfied, and move it into `issues/archive/`; and sweep what the
   change leaves outstanding (a deferred requirement, an open finding, an
   Open call it did not settle, the part of a taken issue it did not do)
   into `issues/` as new issues, each citing the change (§11).
6. **Prune** what can be regenerated, each worktree made for the change's
   tasks (`git -C <clone> worktree remove <wt>`) and any local
   `change/<id>` the go left in the clone, as also when a change is
   abandoned.

## 11 The Project Space

```
<project>-space/
  space.yaml    memory-space manifest
  pod.yaml      repos, merge order, placement
  AGENTS.md     read order for anyone arriving cold
  standards.md  the standards the work meets (the standards' definition)
  tests/        regression suite and its test plan
  changes/<id>/ one folder per change, its docs at the paths their
                definitions give
  changes/archive/<yyyy-mm-dd>-<id>/
  issues/       one file per known item of work no change has satisfied
  issues/archive/  the issues a change took up or satisfied
  decisions/  notes/  lore/
```

**Issues.** `issues/` is the space's list of known work: one record per
bug, gap or wish that no change has satisfied, by its definition
(`docs/issue.md`). Anyone opens one, the human or any agent, through the
librarian; it needs no pod. An open issue is edited in place: its status,
the change that took it up, a progress line. A change's spec lists the
issues it takes up (§5). At integrate (§10) each issue the change took up
or satisfied is closed and moves to `issues/archive/`, and what the change
leaves outstanding is swept into `issues/` as new issues. An abandoned
change sweeps the same way, and leaves the issues it took up open with
their `change:` cleared. An issue settled by ordinary work, outside a pod,
is closed in place with what settled it, and moves at the next integrate.
Issues move to `issues/archive/` only in an integrate commit. Issues are
never deleted: one dropped is closed with why.

**The other folders.** `decisions/` holds one record per decision a
human made about the space or the pod, `<YYYYMMDDTHHMMZ>-<slug>.md`, never
edited (the access grant is one); a change's rulings stay in its plan.
`notes/` holds notes worth keeping beyond a change: a spike's write-up, a
review of the process, a design discussion. `lore/` holds verified
gotchas of the project's tools and environments. Each is filed through
the librarian with the shareable header profile; none is a pod doc, and
no role but the lead writes them.

**Access.** The pod writes `change/<id>` branches in the code repos and the
space's `main`, nothing else: no commit to a code repo's `main`, no
force-push, no merge without the human's word. Ask once, at setup or at the
first pod in a space with no `decisions/*-pod-access.md`: "The pod will
create and push `change/<id>` branches in <repos> and commit its docs to
this space. OK?" On yes, file `decisions/<YYYYMMDDTHHMMZ>-pod-access.md`
with `- by: <handle> <UTC>`, `- words: "<their words>"` and
`- repos: [<repo>, ...]`; a repo added to `pod.yaml` later needs a new
grant. Before the first write on a node, run `access.sh --space
<checkout>` (`--write-code --repo <checkout>`, `--write-space`); when a
check fails, tell the human each missing line and its fix, and give them
the commands instead of writing.

**Writers.** Every commit to the space after its seed goes through its
librarian: agent-mesh's `space-librarian` skill, which checks each doc's
header profile, references and id, and commits one at a time. A lead runs
where it may file into the space, and its session runs that skill itself:
with no mesh; on a mesh where `spaces.yaml` lists the space
`librarian: none` (open), on any node that can push to it; or, when the
space is gatekept, only where its librarian role is held. Elsewhere it says
so at the go and dispatches nothing. Docs use the shareable profile: actors are
handles or `<handle>/<role>`, machines are environment classes, paths are
space-relative or URLs; never a hostname, agent id, mesh task id, home
path or credential name.

**Arriving cold.** Read `AGENTS.md`, then each open change's plan, then
the open issues in `issues/`. Answer "where are we?" from those.

**Older changes.** A change opened under the older forms (a `ledger.md`,
`tasks/` briefs and reports, `evidence/`) is migrated by the lead before
its next dispatch: its tasks into the plan, its ledger lines into the
Progress verbatim under a `migrated` line, and a test plan from its old
test map. Its verify runs again before integrate. Archived changes are
never migrated.

## 12 When things go wrong

- **Debugging.** Reproduce, read the whole error, check what changed. Test
  one hypothesis with the smallest change. After three failed fixes, stop:
  the design is the likelier problem; take it to the human.
- **Disagreeing with a review.** Check the finding against the code; push
  back with reasons when it is wrong or unneeded.
- **Changing course.** Same intent, refined: edit the spec, approval
  reopens for the edit. Narrower scope: integrate what is done, open a new
  change for the rest. Intent changed: a new change, the old one marked
  abandoned.
- **Rulings.** When the spec supports an answer, decide and go on, and
  record the ruling in the plan. A ruling is a decision that changes what
  gets built or parks a finding; reading this file's wording is not one. A
  parking ruling closes a Critical or Important finding only on the
  human's word (§7).
- **Stop and ask** only for: an irreversible or destructive action; a
  security-sensitive one; an effect outside the change's branches and
  folder (merging, pushing a shared branch, spending money or a shared
  allocation); a test run that needs an ask (§8); a question only the human
  can answer that changes what gets built.
- **No operator present.** Don't make the human's calls for them. Hold the
  tasks that wait on an approval, an ask or a merge, and carry on with the
  rest.
- **Stalled changes.** Whenever someone asks where things stand, report as
  stalled each open change whose newest Progress line, `stalled ask` lines
  skipped (with none, the spec's last commit), is 14 days or more before
  now. Unless a `stalled ask` line is under 14 days old, ask the human
  whether to finish, merge or abandon it, and record that you asked.
- **Handoff.** At a stage boundary, record a handoff in the plan with the
  next step. The receiver reruns the newest verify before building on it.

## 13 Talking to the pod

There are no commands; these are examples.

| The human says | What happens |
|---|---|
| "Fix the typo in the README" / "Why does the solver diverge?" | No pod: ordinary work (§2) |
| "Show me the plan first" | A full change waits for the human's skim before dispatch |
| "Run the tests on the Linux server" | The whole-change review, which verifies, runs as a mesh task on `linux-server` (`MESH.md`) |
| "Where are we?" | The `swe-pod` skill reads each open change's plan and answers |
| "Merge it" / "Hand this to `<handle>`" / "Throw it away" | Integrate / a handoff / confirm, then mark abandoned |

Answer in plain words, one question at a time, with full paths to anything
worth opening and every load-bearing fact in the final message.
