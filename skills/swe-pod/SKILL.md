---
name: swe-pod
description: Start a SWE Pod change the operator asked for, read a Project Space's docs to say where each pod change stands, act on the human's go for a pod change as the lead, walk the traceability chain, or set up a new Project Space. Invoke only for a pod the operator explicitly asked for (PROCESS.md §2: "start a pod", "a light pod for ..."), when they ask where its changes stand, say go to a pod change, ask for a traceability check, or when they ask to set up a Project Space (or ask for a pod where none exists). Never start a pod or act on a bare "go" in ordinary conversation.
allowed-tools: Read, Grep, Glob, Bash, Write
---

# swe-pod: read a Project Space and act on it

This skill reads a Project Space's docs and the code repos its `pod.yaml`
names, then does one of these:

| The human | Section |
|---|---|
| asks for a pod ("start a pod", "a light pod for ...") | 3 Start and go |
| asks "where are we?" or for the status | 2 Where things stand |
| says "go", or asks for the next thing to be done | 3 Start and go |
| asks for a traceability check | 4 Trace |
| asks to set up a Project Space, or for a pod where none exists | 5 Set up a space |

`<swe-pod>` is two folders above this skill's real path (resolve the
`skills/swe-pod` link). The process is `<swe-pod>/PROCESS.md`, plus
`<swe-pod>/MESH.md` when a role runs on the mesh; each doc's path and form
is its definition in `<swe-pod>/docs/`. A space keeps no copy of the
process and pins no version: ignore `process:`, `pin:` and `gates:` lines
in an older `pod.yaml`. Run from the space checkout, except section 5;
paths are relative to the space root.

## 1 Read the docs

### 1.1 Where and how

- Read `AGENTS.md`, `pod.yaml`, `space.yaml`, then for each open change its
  spec, design, plan, test plan and reviews, then `decisions/`, then the
  open issues in `issues/` (`PROCESS.md §11`, Issues).
- Read as committed, with `git -C <space> show HEAD:<path>` and
  `git -C <space> ls-tree -r --name-only HEAD`. An uncommitted file is not
  a doc.
- **Open changes** are the folders `changes/<id>/`, `changes/archive/`
  excluded, that hold a spec and whose state (1.3) is not integrated or
  abandoned. One with a `ledger.md` and no plan is under the older forms:
  report it as `needs migration` (`PROCESS.md §11`, Older changes) with
  its newest ledger line, and read nothing more of it.
- **Code repos are read-only** in sections 2 and 4: `git ls-remote`, and
  `fetch`, `log` and `diff` in a local clone. Only the lead (section 3)
  writes to them.
- **Branch head** of `change/<id>` in a repo: the sha
  `git ls-remote <remote> refs/heads/change/<id>` lists, or `<repo> missing`
  when the remote answers and lists none. When the remote cannot be read (a
  placeholder URL, no network), take it from the plan: the end sha of the
  newest `<repo> <sha7>..<sha7>` range in a Progress line; else that repo's
  sha on the go line; else `<repo> missing`.

### 1.2 The spec

- The header is the `- <key>: <value>` lines before the first `##` heading.
  Read `size:`, `owner:`, `repos:`, `supersedes:`, `approved:`,
  `integrated:` and `abandoned:` there only. A state line's UTC is the
  first `YYYY-MM-DDTHH:MMZ` in its value.
- Only `#` lines outside fenced code are headings. A section is named by its
  `##` heading, any leading number ignored.
- Requirements are the `### R<n>` headings under Requirements, their
  scenarios the `#### R<n>.S<m>` headings, quality checks the `### Q<n>`
  headings under Quality, planning instructions the `- P<n>:` lines under
  Planning instructions. A requirement is at risk when its `- risk:` line
  begins `at risk`.
- **Size** is `spike`, `light` or `full`; none is light. Read the retired
  `trivial` and `small` as light, and `medium`, `large` and `project` as
  full.

### 1.3 Change state

The first that holds (`PROCESS.md §4`):

| State | Read from |
|---|---|
| abandoned | the spec has `abandoned:` |
| integrated | the spec has `integrated:` and the folder is under `changes/archive/` |
| proposed | the spec has no `approved:` |
| verified | not a spike; the newest review of the whole-change review task is `pass` and green (1.5) at the current commit set, and no review has an open Critical or Important finding |
| building | the plan's Progress has a dispatch |
| approved | the spec has `approved:` |

### 1.4 The plan

- Tasks are the `### T<n> <title>` headings under Tasks, with the fields
  of their `- <key>:` lines. In `after:`, `T<a> to T<b>` names every task
  numbered a to b, letters included. A role is read less any `swe.` prefix.
- Progress events are the `- <YYYY-MM-DDTHH:MMZ> <event>` lines under
  Progress, with their indented continuations, ordered by UTC and, at the
  same UTC, as written. Their forms are the plan's definition.
- Task states, closed reviews and open findings: the plan's definition,
  "Task states". The whole-change review is the task with
  `reviews: change`.

### 1.5 Reviews and green

A review is a file under `changes/<id>/reviews/`, named by the review's
definition, whose front matter's `task:` is its review task; the newest of
a task is the one with the newest UTC.

**Current commit set.** Each repo in the spec's `repos:` at its branch head
(1.1), and the space's `changes/<id>/tests/` and `tests/`. A review is at
it when each repo's sha in its `commit_set` matches (7 hex digits suffice)
and `git -C <space> diff --quiet <its space sha> HEAD -- changes/<id>/tests tests`
exits 0.

**Required results** (`PROCESS.md §8`, Verify):

- every scenario of the spec, under `scenarios:`;
- every suggestion test in `changes/<id>/tests/`, under `suggestions:` as
  `T<n>.TS<k>`;
- every regression test, under `regression:`, keyed by its row in
  `tests/test-plan.md`; a test in `tests/<change>/` with no row there (an
  older suite) is keyed `<change>/<test name>`, its class read from its own
  `class:` line, else live;
- each repo in the spec's `repos:` under `unit:`, `pass` or `none-present`;
- every quality check under `quality:`, and there too, as `S<n>`, each
  `standards.md` entry carrying a `- check:` (`<swe-pod>/docs/standards.md`,
  "Checks"); with neither, `quality: none-declared`.

**Selection.** `selection: targeted` picks a regression test that is script
class and whose Reads hold a `touched:` path of that repo, a folder
standing for all under it; or one of agent or live class that the
change's test plan names. `selection: full`, or no `selection:`, picks
every one. Touched paths, for each repo whose remote can be read, are
`git -C <clone> diff --name-only <base> <head>` after a fetch, the base
being `git -C <clone> merge-base origin/<default> <head>`; a review whose
`touched:` leaves one out is not green. For a remote that cannot be read,
use the review's own `touched:`.

**Green.** By `PROCESS.md §8`: every required result is `pass`, except a
regression test `not-selected` under targeted selection that it does not
pick, a standards check `not-selected` whose entry applies to no repo in
the spec's `repos:`, and `superseded by <key>` when `<key>` passes in the
same review and the spec's `supersedes` lists a requirement of that test's
change. A missing result is a bar.

**Shards** (`MESH.md §4`). The shards are the tasks with a letter suffix
named by some review's `shard:`. The shards' space commit is the newest
commit of the plan holding all their dispatch lines. They are green
together when each shard's newest review is at the current commit set with
that space commit, none gives a bar, and together they give every required
result.

## 2 Where things stand

Answer from `AGENTS.md` and each open change's docs (section 1). For each
open change say, in plain words: its state, size and owner; each repo's
branch head; each task with its role, where it runs (its newest dispatch,
else its role's `placement:`, none meaning local) and its state; the
newest whole-change review and whether it is green; open findings by
severity; and what is next:

| State | Next |
|---|---|
| proposed | approval of the spec, by the human |
| approved, full, no plan Tasks | the plan, by the spec author or planner |
| approved, otherwise | the go, by the lead |
| building, verified | the first ready task and its role; with none ready: a shard out of date, integrate when verified, the write-up for a finished spike, or the dispatched and blocked tasks |

Give the full path of each plan and of any doc worth opening. Nothing is
filed for this answer, except a `stalled ask` line.

**Stalled** (`PROCESS.md §12`, "Stalled changes") is measured against now,
the clock's UTC. A change's last event is its newest Progress line,
skipping `stalled ask` lines, or with none the commit that last changed its
spec:

```
TZ=UTC git -C <space> log -1 --format=%cd \
  --date=format-local:%Y-%m-%dT%H:%MZ HEAD -- changes/<id>/spec.md
```

When that is 14 days or more before now, say the change is stalled since
that UTC, and ask the human whether to finish, merge or abandon it, unless
its plan has a `stalled ask` line under 14 days old. When you ask, append
the `stalled ask` line to its plan and file the plan through the space's
librarian: agent-mesh's `space-librarian` skill, run in this session where
this node may file into the space: the space is open (`librarian: none`),
this node holds its gatekeeping role, or there is no mesh (`PROCESS.md §11`,
"Writers"); elsewhere file nothing and
say so. A change with no plan yet gets the line in a new plan with only its
header and Progress.

## 3 Start and go

**Start.** "Start a pod for ...", "a light pod for ..." (`PROCESS.md §2`)
opens a change; with no Project Space, section 5 comes first. The spec
author is the human's own session by default (`PROCESS.md §5`, "Who writes
the spec"): read `<swe-pod>/agents/swe-spec.md` and act as it for the new
change. For a spec author in a tab, a subagent or a mesh agent, follow that
paragraph and `MESH.md §5`, "Relayed spec".

**Go.** "Go", or "do the next thing", on a pod change means acting as its
lead: read `<swe-pod>/agents/swe-lead.md` and follow it for that change.
The lead's definition owns the go's branches, the plan, dispatch and
filing. With the spec not approved, dispatch nothing and say:

```
Not dispatched: the spec at changes/<id>/spec.md awaits approval.
```

## 4 Trace

The trace walks each open change's chain, requirement to task to commit to
test to review, and reports each missing link. It files nothing.

1. **Requirement to task.** Once the plan has Tasks, each requirement needs
   a build task whose `serves:` names it, alone or in `R<a> to R<b>`.
2. **Scenario to test plan.** Each scenario needs a row in the test plan.
   Once the change has a verifying review, a row whose Test is a blind test
   needs that test in `changes/<id>/tests/`, or after integrate in
   `tests/<id>/` when kept and in the archive folder's `tests/` when not.
3. **Task to commit.** Each build task with a DONE or DONE_WITH_CONCERNS
   line needs a commit on its repo's `change/<id>` with both trailers:

   ```
   git -C <clone> fetch origin change/<id>
   f='%H %(trailers:key=Change,valueonly,separator=%x2C)'
   f="$f %(trailers:key=Task,valueonly,separator=%x2C)"
   git -C <clone> log --format="$f" origin/change/<id>
   ```

4. **Test to review.** Once the change has a verifying review, each test in
   `changes/<id>/tests/` needs a result in the newest: `test_R<n>_S<m>_*`
   under `scenarios:` as `R<n>.S<m>`, `test_T<n>_TS<k>_*` under
   `suggestions:` as `T<n>.TS<k>`; when sharded, in the newest review of
   the shard whose `tests:` lists it.
5. **Review current.** The newest verifying review, or each shard's, is at
   the current commit set (1.5).
6. **Instruction honored.** Each `- P<n>:` line of the spec is named by id
   in some task's `honors:` (or elsewhere in a task's entry), or by a
   Progress ruling.

Print for each change this first line, then one line per break, in step
order and by id within a step (`R2` before `R10`, test names in byte order).
The lines are exact:

```
TRACE <change id>: <n> breaks
BREAK requirement-without-task <Rn>
BREAK scenario-without-test <Rn.Sm>
BREAK task-without-commit T<n>
BREAK test-without-result <test name>
BREAK review-stale <review file name>
BREAK instruction-not-in-plan <Pn>
```

`<n>` counts the BREAK lines, `0` when there are none.

## 5 Set up a space

"Set up a project space for X", or a request for a pod where no Project
Space exists: set the space up, then carry on with the pod. A space exists
when the session is in a checkout whose `space.yaml` says `kind: project`,
or one is loaded. `<swe-pod>/new-space.sh` does the work; turn the human's
words into its options.

1. **Options.** Ask only for what you cannot work out, one question at a
   time:

   | Option | From |
   |---|---|
   | `--name` | the project's name, lowercased, hyphens for spaces |
   | `--title` | one line drafted from their description |
   | `--repo` | each code repo they name, as a local clone path; ask where one not found locally is |
   | `--depends` | with two or more repos, the merge order: a repo that imports or builds on another merges after it |
   | `--pods` | the folder task worktrees go in: the one the operator's guidance sets, else the default `~/pods` |
   | the rest | the script's defaults; "keep it local" is `--local`, "make it private" is `--visibility private` |

2. **Show the plan.** Run `<swe-pod>/new-space.sh <options> --dry-run` and
   show its output as is. Say in one line what a yes does: the GitHub repo
   it creates, if any, the seed commit and push, on a mesh the bus mount
   commit and push, the pods folder it makes, and the git-gate allowlist
   lines, the pods folder's among them; and that a yes grants the pod its
   access (`PROCESS.md §11`, "Access"). Ask for a yes; rerun the dry run
   for any correction.
3. **On a yes, run it** without `--dry-run`. If the operator's guidance
   still forbids a step, run nothing that commits or pushes and give them
   the full command. On failure report the step and its message; a rerun
   resumes.
4. **Access.** File the grant as `PROCESS.md §11` Access gives it, with the
   human's yes as its words. Run
   `<swe-pod>/access.sh --space <checkout> --write-space --write-code` with
   each code clone as `--repo` and the pods folder as `--pods`, and give
   each MISSING line with its fix.
5. **Placement, mesh only.** When the human says where roles run, add
   `placement:` to `pod.yaml` as `MESH.md §1` gives it, environment classes
   only, after checking each class for a live node there. Without a mesh,
   leave it out.
6. **Standards.** Survey them and write `standards.md` by the standards'
   definition, `<swe-pod>/docs/standards.md` ("The survey").
7. **Report** the checkout's full path and remote, the access check, and
   the standards one line each. When a pod was asked for, continue there.

The seed commit holds templates, not docs, so the script makes it; every
later commit to the space goes through the librarian (steps 4 to 6).

## What it writes

In its own steps: a `stalled ask` line (section 2), and at setup the
access grant, `pod.yaml`'s placement and `standards.md`, each through the
space's librarian; at setup, through `new-space.sh`, the seed commit, its
remote, the pods folder and on a mesh the bus mount. Nothing in a code
repo, except what the spec author's and the lead's definitions make it
write in section 3. No hostname, agent id, mesh task id, home path or
credential name in any doc.
