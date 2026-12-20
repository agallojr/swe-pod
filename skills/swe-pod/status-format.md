# STATUS.md format

`STATUS.md`, at the space root, is built by the `swe-pod` skill from the
records as `SKILL.md` section 1 reads them, and never edited by hand
(`PROCESS.md §14`). Two agents that build it from the same records write the
same bytes.

## Layout

The lines below are exact; `<angle brackets>` are filled in by the rules
that follow.

```text
# Status: <space id>

Generated from the records; never edited by hand. As of <UTC>.

- open changes: <n> (<state>: <k>, ...)

## <id>   state: <state>   size: <size>   owner: <handle>

- approvals: spec <handle> <UTC>, ..., go <handle> <UTC>
- branches: change/<id>: <repo> <sha7>, ...
- tasks: waiting <k>, ready <k>, dispatched <k>, done <k>, blocked <k>

| task | role | runs | state | latest |
|---|---|---|---|---|
| T<n> | <role> | <local or mesh> | <task state> | <UTC> <event> |

- latest evidence: <ev id>, <env>, <green|not green>: <results>
- open findings: Critical <n>, Important <n>, Minor <n>
- stalled: no ledger event since <UTC>
- next: <next>
```

One `## <id>` section per open change, in byte order of the ids. The
`stalled:` bullet appears only for a stalled change. A change with no task
yet has `- tasks: none yet` and no table. Blocks are separated by one empty
line, no line has trailing spaces, and the file ends with one newline.

## Header

- **Space id:** the `id:` value in `space.yaml`.
- **As of:** the newest UTC, as `YYYY-MM-DDTHH:MMZ`, among every ledger line
  under `changes/`, archive included; the UTC that begins each record name
  under `changes/*/evidence/`, `handoffs/` and `decisions/`
  (`20261102T1412Z` is `2026-11-02T14:12Z`); and each `approved:`,
  `integrated:` or `abandoned:` line of a spec header. With none:
  `As of no records yet.`
- **open changes:** `<n>` counts the changes proposed, approved, building or
  verified; the parenthesis lists each of those states with at least one
  change, in that order. With none: `- open changes: 0`.

## Per open change

- **Heading:** id, state (`SKILL.md` 1.3), size (1.2, retired names mapped)
  and the spec's `owner:`, three spaces apart.
- **approvals:** `spec <handle> <UTC>` for each `approved:` line, in order,
  then `go <handle> <UTC>` from the go line (`go <UTC>` when it names no
  handle). With none: `- approvals: none`.
- **branches:** `- branches: none yet` before the go line; after it, each
  repo of the spec's `repos:`, in order, as `<repo> <sha7>` or
  `<repo> missing`, by the branch-head rule (1.1).
- **tasks:** the count in each task state, zeros included.
- **latest evidence:** `- latest evidence: none` until the change has an
  evidence record. Then `<ev id>, <env>, <green|not green>` by 1.6, then
  `, stale` when it is not at the current commit set, then `: ` and these,
  joined by `, `:
  - `scenarios <p>/<n> pass` over the spec's scenarios;
  - `regression <p>/<n> pass[, <k> not-selected][, <j> superseded]`, only
    when the space has regression tests: `<n>` counts those that need a
    pass, and `<k>` and `<j>` those whose `not-selected` or `superseded`
    result is no bar, each part only when not 0;
  - `unit <repo> <pass|fail|none-present|missing>` for each spec repo;
  - `quality none-declared`, or `quality <p>/<n> pass`;
  - `x-suggestions <p>/<n> pass`, only when `changes/<id>/tests/` holds a
    suggestion test.

  A sharded verify (1.7) shows each shard's latest record, in task order:

  ```text
  - latest evidence: sharded, <green|not green>: <results>
    - <shard id>: <ev id>, <env>, <green|not green>[, stale]: <results>
    - <shard id>: none
  ```

  The first line is green when the shards are green together; its results
  are over all their latest records, a result passing when one passes it
  and none bars it, and a repo's `unit` being `fail` if any gives `fail`,
  else the first of `pass` and `none-present` that one gives, else
  `missing`. A shard's line counts only the results its record gives, and
  leaves out a kind it gives none of.
- **open findings:** the totals of "Open findings", below.
- **stalled:** shown when the change's newest ledger event is 14 days or
  more before "As of" (`PROCESS.md §12`), giving that event's UTC. A change
  with no ledger event is measured from the commit that last changed its
  `spec.md`:

  ```
  TZ=UTC git -C <space> log -1 --format=%cd \
    --date=format-local:%Y-%m-%dT%H:%MZ HEAD -- changes/<id>/spec.md
  ```

- **next:** by state:

  | State | `next:` |
  |---|---|
  | proposed | `next: approval of changes/<id>/spec.md, by the human` |
  | approved, full, no `plan.md` | `next: the plan, by the spec author or planner` |
  | approved, otherwise | `next: the go, by the lead` |
  | building, verified | the first ready task: `next: T<n> -> <role> (<local or mesh>, <env class or any>)` |

  An undispatched task's place is its role's `placement:` entry in
  `pod.yaml`: none or `local` gives `local, any`, a class gives
  `mesh, <class>`. With no ready task, the first of these that holds:
  - a shard is out of date: `next: re-run T<a>[, T<b>] at the current commit set`;
  - verified: `next: integrate, by the lead with the human`;
  - a spike whose tasks are all done: `next: the write-up in notes/, by the lead`;
  - a task is dispatched or blocked:
    `next: none ready; dispatched: T<a>, T<b>; blocked: T<c>`, leaving out
    an empty list;
  - otherwise: `next: the next brief, by the lead`.

## The task table

One row per task (`SKILL.md` 1.4), in task order: by number, a letter suffix
after the bare number (`T19`, `T19a`, `T20`).

- **role:** the first word of the task's role.
- **runs:** `local` or `mesh`, from its newest dispatch line, or before one
  from its role's placement, as for `next:`.
- **latest:** its newest event, as below, or `-`.

### Task states

The first that holds:

1. **done.**
   - A build task: it has reported, and when a `Review of T<m>` task reviews
     it, that review is closed.
   - A `Review of T<m>` task: T<m>'s review is closed. An older wave review:
     the review of each build task it covers is closed.
   - Any other review task, the whole-change review included: its own
     review is closed.
   - A test, doc or lead task: it has reported.
2. **blocked.** Its newest status line, newer than its newest dispatch, is
   BLOCKED or NEEDS_CONTEXT; or a not-dispatched line names it and no
   dispatch of it is newer.
3. **dispatched.** A dispatch line names it.
4. **ready.** It is not held and every task in its `after` list is done. A
   `Review of T<m>` task, or an older wave review, is ready instead once the
   build tasks it reviews have reported and the rest of its `after` list is
   done.
5. **waiting.** Anything else, held tasks included.

### Latest

A task's events are the dispatch, status, fix-round, at-base,
returned-to-test, harness-error and not-dispatched lines that name it; a
review task's also include the review lines of what it reviews (1.4). The
newest has the latest UTC, and of those was written last. The cell is its
UTC, a space and:

| Event | Cell text after the UTC |
|---|---|
| dispatch | `dispatch -> <role> (<as the line gives it>)` |
| status | the status word, then `, <repo> <sha7>..<sha7>` and `, unit <p>/<n> pass` when the line has them |
| done in words (an older ledger) | `DONE` |
| review | `review: ` or `review r<k>: `, `spec ok` or `spec issues`, then `; ` and the counts as `<k> <Severity>`, Critical, Important, Minor, zeros left out, or `none` |
| fix round | `fix round <r>/<cap>: <a> addressed, <o> open` |
| at base | `at base: <f> fail, <p> pass`, over the tests the line names |
| harness error | `harness error, attempt <k>` |
| not dispatched | `not dispatched` |
| returned to test | `returned to test: <test name>` |

A `|` inside a cell is written `\|`.

## Open findings

- **Critical and Important.** For each task with a review line, take its
  newest review or fix-round line. A review line gives its counts. A
  fix-round line's `<o> open` counts as Critical up to the Critical count of
  the review before it, the rest as Important. A newer
  `Ruling: T<n> open findings` line makes the task's count 0. Sum over the
  tasks.
- **Minor.** The sum of the Minor counts of every review line; none closes
  before integrate.

## Same records, same text

- Nothing comes from the wall clock, the session, the node or the space's
  own commit sha; every UTC is copied from a record, and stalled is measured
  against "As of", not today.
- Lists keep fixed orders: the spec's for repos and approvals, byte order
  for change ids, task order for tasks. Empty cases have fixed text:
  `none`, `none yet`, `-`, `0`.
- Records are read as committed, and branch heads by 1.1, so the text
  changes only when a record or a branch head does.

## Example

```markdown
# Status: proj:demo

Generated from the records; never edited by hand. As of 2026-11-02T15:20Z.

- open changes: 1 (building: 1)

## add-greeting   state: building   size: light   owner: ana

- approvals: spec ana 2026-11-01T15:20Z, go ana 2026-11-02T14:00Z
- branches: change/add-greeting: greeter 8e1d0c4
- tasks: waiting 0, ready 1, dispatched 0, done 1, blocked 0

| task | role | runs | state | latest |
|---|---|---|---|---|
| T1 | build | local | done | 2026-11-02T14:41Z DONE, greeter 77b01d4..8e1d0c4, unit 14/14 pass |
| T2 | review | local | ready | - |

- latest evidence: none
- open findings: Critical 0, Important 0, Minor 0
- next: T2 -> review (local, any)
```
