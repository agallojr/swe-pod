---
name: swe-pod
description: Read a SWE Pod Project Space's records to say where each pod change stands, regenerate STATUS.md, act on the human's go for a pod change as the lead, walk the traceability chain, or set up a new Project Space. Invoke only for a pod the operator explicitly asked for (PROCESS.md §2), when they ask where its changes stand, say go to a pod change, ask for STATUS.md or a traceability check, or when they ask to set up a Project Space (or ask for a pod where none exists). Never start a pod or act on a bare "go" in ordinary conversation.
allowed-tools: Read, Grep, Glob, Bash, Write
---

# swe-pod: read a Project Space and act on it

This skill reads a Project Space's records and the code repos its `pod.yaml`
names, then does one of these:

| The human | Section |
|---|---|
| asks "where are we?" or for the status | 2 Where things stand |
| asks for `STATUS.md` | 3 Regenerate STATUS.md |
| says "go", or asks for the next thing to be done | 4 Go |
| asks for a traceability check | 5 Trace |
| asks to set up a Project Space, or for a pod where none exists | 6 Set up a space |

`<swe-pod>` is two folders above this skill's real path (resolve the
`skills/swe-pod` link). The process is `<swe-pod>/PROCESS.md`, plus
`<swe-pod>/MESH.md` when a role runs on the mesh; the record forms are
`<swe-pod>/templates/records/`. A space keeps no copy of the process and pins
no version: ignore `process:`, `pin:` and `gates:` lines in an older
`pod.yaml`. Run from the space checkout, except section 6; paths are relative
to the space root.

## 1 Read the records

### 1.1 Where and how

- Read `AGENTS.md`, `STATUS.md`, `pod.yaml`, `space.yaml`, then for each
  change its `spec.md`, `plan.md`, `ledger.md`, `tasks/` and `evidence/`, then
  `handoffs/` and `decisions/`.
- Read as committed, with `git -C <space> show HEAD:<path>` and
  `git -C <space> ls-tree -r --name-only HEAD`. An uncommitted file is not a
  record.
- **Open changes** are the folders `changes/<id>/`, `changes/archive/`
  excluded, that hold `spec.md` or `intent.md` and whose state (1.3) is not
  integrated or abandoned.
- **Code repos are read-only** in sections 2, 3 and 5: `git ls-remote`, and
  `fetch`, `log` and `diff` in a local clone. Only the lead (section 4) writes
  to them.
- **Branch head** of `change/<id>` in a repo: the sha
  `git ls-remote <remote> refs/heads/change/<id>` lists, or `<repo> missing`
  when the remote answers and lists none. When the remote cannot be read (a
  placeholder URL, no network), take it from the records: the end sha of the
  newest `<repo> <sha7>..<sha7>` range on a ledger line, or of a fix-round
  line's bare range when its task touches that repo alone; else that repo's
  sha on the go line; else `<repo> missing`.

### 1.2 The spec

- The header is the `- <key>: <value>` lines before the first `##` heading.
  Read `size:`, `owner:`, `repos:`, `supersedes:`, `approved:`,
  `integrated:` and `abandoned:` there only. A state line's UTC is the
  first `YYYY-MM-DDTHH:MMZ` in its value; `abandoned:` gives
  `<handle> <UTC> <reason>`, or in an older spec `<UTC> <reason>`.
- Only `#` lines outside fenced code are headings. A section is named by its
  `##` heading, any leading number ignored (`## 3. Requirements`).
- Requirements are the `### R<n>` headings under Requirements, and their
  scenarios the `#### R<n>.S<m>` headings. A requirement is at risk when its
  `- risk:` line begins `at risk`; `low`, an older `small`, any other value
  or no risk line is not at risk. Quality checks are the `### Q<n>` headings
  under Quality, and planning instructions the `- P<n>:` lines under
  Planning instructions; with no such section there are none.
- **Size** is `spike`, `light` or `full`; a spec with no size line is light.
  Older specs use retired names: read `trivial` and `small` as light, and
  `medium`, `large` and `project` as full.

### 1.3 Change state

The first that holds (`PROCESS.md §4`):

| State | Read from |
|---|---|
| abandoned | the header has `abandoned:` |
| integrated | the header has `integrated:` and the folder is under `changes/archive/` |
| proposed | no `approved:` line, or only `intent.md` so far (a relayed spec, `MESH.md §5`) |
| verified | not a spike; the latest evidence is green at the current commit set (1.6, or 1.7 when sharded), and the whole-change review is closed (1.5) |
| building | the ledger has a dispatch line |
| approved | the header has `approved:` |

The **whole-change review** is the plan task titled `Whole-change review`,
or in a change with no plan its review task. A change with neither needs the
evidence alone.

### 1.4 Tasks

- **With a `plan.md`**, the tasks are its `### T<n> <title>` headings, each
  with the fields of its `- <key>:` lines (`role`, `repo`, `after`, `serves`,
  `risk`). Older plans may also list tasks as rows of a table whose first
  cell is a task id, or give shared fields in a heading that opens with
  several ids (`### T19a and T19b <title>`, not itself a task); read those
  the same way.
- **With no plan** (light, spike, or full before its plan), the tasks are the
  briefs `tasks/T<n>-brief.md`, with the fields of the `- <key>:` lines in
  the brief's header and `## Task`, and any task a dispatch line names.
- A task id is `T`, a number and an optional lowercase letter (`T19a`). In
  `after:`, `T<a> to T<b>` names every task numbered a to b, letters
  included; text after the closing bracket is a comment. A task with no
  `role:` takes the role its newest dispatch line names.
- A **review task** titled `Review of T<m>` reviews T<m>; its review lines
  name T<m>. Every other review task, the whole-change review included,
  reviews the change, and its review lines name its own id. An older plan's
  `Review of wave <w>` reviews the build tasks its `after:` names, by their
  own review lines.
- A `done when:` line is for the task's agent (`PROCESS.md §5`, "Plan")
  and is not read here. Task states come from the ledger
  (`status-format.md`, "Task states"): a build task not at risk is done
  once it has reported.

### 1.5 The ledger

The ledger is the fenced block of `ledger.md`. An event is a line that
begins with a UTC `YYYY-MM-DDTHH:MMZ`, with the indented lines that continue
it, ordered by UTC and, at the same UTC, as written. The forms are in
`templates/records/ledger.md`; an event is read by what follows the UTC:

- `dispatch T<a>[, T<b>] -> <role> (...)`: dispatches each id before `->`.
  A `spec round` line is not a dispatch.
- `T<n> DONE`, `DONE_WITH_CONCERNS`, `BLOCKED` or `NEEDS_CONTEXT`: a status
  line. An older line that says in words that T<n> is done or complete is a
  DONE line.
- `T<n> review:` or `T<n> review r<k>:`: a review of T<n>, with counts per
  severity after the `;`, or `none`.
- `T<n> fix round <r>/<cap>: <a> addressed, <o> open`.
- `Ruling: T<n> open findings parked: ...; on <handle>'s word`: closes the
  Critical and Important findings then open on T<n>. Only a ruling that
  ends `on <handle>'s word` closes them (`PROCESS.md §12`, "Rulings"); a
  `Ruling: T<n> open findings` line before `2026-12-20T00:00Z` keeps its
  old meaning and closes them without it. Any other ruling closes none.
- `stalled ask: <handle> asked to finish, merge or abandon`: names no task.
  Section 2 reads it, and the stalled measure skips it.
- `go`, `T<n> at base:`, `T<n> returned to test:`, `T<n> harness error:`,
  `T<n> not dispatched:`, `size <old> -> <new> by <handle>`,
  `merged change/<id>:`, and `approval reopened for <Rn>; held T<a>[, T<b>]`,
  which holds those tasks until a later `spec approved by` line.

A task has **reported** when its newest status line is DONE or
DONE_WITH_CONCERNS and no dispatch of it is newer. A task's review is
**closed** when the ledger has a review line for it and it has no open
Critical or Important finding (`status-format.md`, "Open findings"). Task
states, findings and latest results come from the ledger alone.

### 1.6 Evidence and green

An **evidence record** is a file in `changes/<id>/evidence/` whose front
matter has `id: ev-...`; the latest is the newest id. A record with a
`shard:` key is a mesh shard record (1.7).

**Current commit set.** Each repo in the spec's `repos:` at its branch head
(1.1), and the space's `changes/<id>/tests/` and `tests/`. A record is at it
when each repo's sha in its `commit_set` matches (7 hex digits suffice) and
`git -C <space> diff --quiet <its space sha> HEAD -- changes/<id>/tests tests`
exits 0.

**Required results** (`PROCESS.md §8`):

- every scenario of the spec, under `scenarios:` by its id;
- every suggestion test `test_T<n>_TS<k>_*.md` in `changes/<id>/tests/`,
  under `x-suggestions:` as `T<n>.TS<k>`;
- every regression test, under `regression:`: each `test_*.md` directly in
  `tests/<change>/`, where `changes/archive/*-<change>/` exists, keyed
  `<change>/<test name>`, and each directly in `tests/`, keyed by its test
  name. A test name is the file name without `.md`; fixtures deeper down are
  no tests;
- each repo in the spec's `repos:` under `unit:`, `pass` or `none-present`.
  `pass` means no test fails at the head that passed at the base; a test
  failing at both is listed under `at_base_fail:` and is no bar
  (`PROCESS.md §8`, "Results and the green rule");
- every declared quality check under `quality:`, or `quality: none-declared`.

A result is `pass`, `fail`, `not-run (cap <n> s)`, `harness-error`,
`not-selected` or `superseded by <key>`.

**Selection.** `selection: targeted` picks a regression test that is script
class and has a `deliverables:` entry `<repo>:<path>` (less any
` as <name>`) equal to, or a folder holding, a `touched:` path of that repo,
where an empty path or `.` is the whole repo; or one of agent or live class
that the plan's test map, or a light change's brief, names. `selection: full`,
or no `selection:` key, picks every one.

- Class is the test's `class:`. An older test with only `mode:` is script
  class for `inspect` or `script`, agent for a mode beginning `agent` or
  `desk`, live for one beginning `live`. A test with neither is live.
- Touched paths, for each repo whose remote can be read, are
  `git -C <clone> diff --name-only <base> <head>` after
  `git -C <clone> fetch origin`, with the branch head and the base of
  `PROCESS.md` §8 Verify, `git -C <clone> merge-base origin/<default> <head>`.
  A record whose `touched:` leaves one out is not green. For a remote that
  cannot be read, use the record's own `touched:`.

**Green.** Every required result is `pass`, except two that are no bar on a
regression test: `not-selected` under targeted selection for a test it does
not pick, and `superseded by <key>` when `<key>` passes in the same record
and the spec's `supersedes` lists a requirement `<change>/R<n>` of that
test's change. Anything else is a bar, a missing result included.

### 1.7 Sharded verify (mesh)

By `MESH.md §4`. The shards are the plan tasks with a letter suffix named by
some record's `shard:`. A shard's latest record is the newest
`ev-<UTC>-<shard id>` with that `shard:`; its `tests:` lists what it ran. The
shards' space commit is

```
git -C <space> log -1 --format=%h HEAD -- changes/<id>/tasks/<shard id>-brief.md ...
```

over every shard's brief. A shard's record is at the current commit set as in
1.6, with its space sha equal to the shards' space commit; otherwise it is
out of date. The shards are **green together** when every shard has a
latest record at the current commit set, none gives a bar (a missing result
aside; a `superseded by` key is looked for in all of them), and together
they give every required result.

## 2 Where things stand

Answer from `AGENTS.md`, `STATUS.md` and the ledgers. Use the committed
`STATUS.md` when its "As of" equals the newest UTC in the records
(`status-format.md`, "Header"); otherwise build the same content as in
section 3 without filing it, and say `STATUS.md` is behind.

For each open change say, in plain words, its state and its `next:`, then
anything blocked, any open Critical or Important finding, and any shard out
of date. Give the full path to `STATUS.md` and to any record worth opening.

**Stalled** (`PROCESS.md §12`, "Stalled changes") is measured here only,
against now, the clock's UTC; `STATUS.md` carries no stalled flag. A
change's last event is its newest ledger event, skipping `stalled ask`
lines, or with none the commit that last changed its `spec.md`:

```
TZ=UTC git -C <space> log -1 --format=%cd \
  --date=format-local:%Y-%m-%dT%H:%MZ HEAD -- changes/<id>/spec.md
```

When that is 14 days or more before now, say the change is stalled since
that UTC. Ask the human whether to finish, merge or abandon it, unless its
ledger has a `stalled ask` line under 14 days old. When you ask, file
`<UTC> stalled ask: <handle> asked to finish, merge or abandon` in its
ledger, `<handle>` the human asked, through the space's librarian as in
section 3 step 3 (from the ledger template when it has no ledger), then
regenerate `STATUS.md`.

## 3 Regenerate STATUS.md

1. Read the records (section 1) and build the text by `status-format.md`.
2. If it equals the committed `STATUS.md`, file nothing and say so.
3. Otherwise write it at the space root and file it through the space's
   librarian: agent-mesh's `space-librarian` skill when this session holds
   the librarian, or else send it to the role that does. Report the `FILED`
   or `REFUSED` line.

Filing `STATUS.md` adds no ledger line. For a dry run, stop after step 2 and
print the text.

## 4 Go

"Go", or "do the next thing", on a pod change means acting as its lead: read
`<swe-pod>/agents/swe-lead.md` and follow it for that change. The lead's
definition owns the go's branches, the briefs, dispatch, the ledger and
filing. This skill adds only:

1. With no `approved:` in the spec's header, dispatch nothing and say,
   with the id filled in:

   ```
   Not dispatched: the spec at changes/<id>/spec.md awaits approval.
   ```

2. The ready tasks, and which is next, are those `status-format.md` gives
   ("Task states" and `next:`).
3. Once the lead's records are filed, regenerate `STATUS.md` (section 3).

## 5 Trace

The trace walks each change's chain, requirement to task to commit to test
to evidence, and reports each missing link. It files nothing.

1. **Requirement to task.** Once the change has a plan, or with no plan a
   build brief: each requirement needs a build task whose `serves:` names
   it, alone or in `R<a> to R<b>`.
2. **Scenario to test.** With a plan: each scenario needs a test map row
   naming a test. `T<n> done-when` needs no file; any other test, once the
   change has evidence, needs `<test name>.md` in `changes/<id>/tests/`, or
   after integrate in `tests/<id>/` when its Keep cell is `keep` and in the
   archive folder's `tests/` when not. With no plan: once the change has
   evidence, each scenario needs a result in the latest; after integrate a
   blind test is placed the same way by its Keep cell in the `## Test map`
   of the newest test brief that names it, and with none as not kept.
3. **Task to commit.** Each build task that has reported needs a commit on
   its repo's `change/<id>` with both trailers, `Change: <id>` and
   `Task: T<n>`:

   ```
   git -C <clone> fetch origin change/<id>
   f='%H %(trailers:key=Change,valueonly,separator=%x2C)'
   f="$f %(trailers:key=Task,valueonly,separator=%x2C)"
   git -C <clone> log --format="$f" origin/change/<id>
   ```

4. **Test to evidence.** Once the change has evidence, each `test_*.md` in
   `changes/<id>/tests/` needs a result in the latest:
   `test_R<n>_S<m>_<slug>` under `scenarios:` as `R<n>.S<m>`, and
   `test_T<n>_TS<k>_<slug>` under `x-suggestions:` as `T<n>.TS<k>`. When
   sharded, in the latest record of the shard whose `tests:` lists it.
5. **Evidence current.** The latest evidence, or each shard's latest
   record, is at the current commit set (1.6, 1.7).
6. **Instruction to plan.** Each `- P<n>:` line of the spec appears
   verbatim in the plan's Global constraints, or with no plan in each build
   brief's.

Print for each change this first line, then one line per break, in step
order and by id within a step (`R2` before `R10`, test names in byte order).
The lines are exact:

```
TRACE <change id>: <n> breaks
BREAK requirement-without-task <Rn>
BREAK scenario-without-test <Rn.Sm>
BREAK task-without-commit T<n>
BREAK test-without-evidence <test name>
BREAK evidence-stale <ev id>
BREAK instruction-not-in-plan <Pn>
```

`<n>` counts the BREAK lines, `0` when there are none.

## 6 Set up a space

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
   | the rest | the script's defaults; "keep it local" is `--local`, "make it private" is `--visibility private` |

2. **Show the plan.** Run `<swe-pod>/new-space.sh <options> --dry-run` and
   show its output as is. Say in one line what a yes does: the GitHub repo
   it creates, if any, the seed commit and push, on a mesh the bus mount
   commit and push, and the git-gate allowlist lines; and that a yes grants
   the pod its access (`PROCESS.md §11`, "Access"). Ask for a yes; rerun
   the dry run for any correction.
3. **On a yes, run it** without `--dry-run`. If the operator's guidance
   still forbids a step, run nothing that commits or pushes and give them
   the full command. On failure report the step and its message; a rerun
   resumes.
4. **Access.** File `decisions/<UTC>-pod-access.md` from the grant template,
   with the human's yes as its words. Run
   `<swe-pod>/access.sh --space <checkout> --write-space --write-code` with
   each code clone as `--repo`, and give each MISSING line with its fix.
5. **Placement, mesh only.** When the human says where roles run, add
   `placement:` to `pod.yaml` as `MESH.md §1` gives it, environment classes
   only, after checking each class for a live node there. Without a mesh,
   leave it out.
6. **Standards.** Survey them and write `standards.md` by `PROCESS.md §11`,
   "Standards".
7. **Report** the checkout's full path and remote, the access check, and
   the standards one line each. When a pod was asked for, continue there.

The seed commit holds templates, not records, so the script makes it; every
later commit to the space goes through the librarian (steps 4 to 6).

## What it writes

In its own steps: `STATUS.md`, a `stalled ask` ledger line (section 2), and
at setup the access grant, `pod.yaml`'s placement and `standards.md`, each
through the space's librarian; at setup, through `new-space.sh`, the seed
commit, its remote and on a mesh the bus mount. Nothing in a code repo, except what the lead's definition makes it
write in section 4. No hostname, agent id, mesh task id, home path or
credential name in any record.
