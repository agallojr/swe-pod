# Doc: the review

What a reviewer found, one review per round: the points the reviewer's
role says it looks for, each answered, then the findings. A review that
verifies also gives verify's results.

- **Path:** `changes/<id>/reviews/T<r>-<UTC>.md`, `T<r>` the review task,
  `<UTC>` as `YYYYMMDDTHHMMZ`, the minute it is written or the next free
  one. Each round writes a new file; the newest UTC is the latest. Never
  edited once filed.
- **Written by:** the reviewer (`agents/swe-review.md`), who also returns
  its review line for the plan's Progress in its lines file.
- **Read by:** the lead; the fix round's agent, for its findings; the next
  reviewer.

## Rules

- One `##` section per point of the reviewer's "What you look for", in its
  order, each saying what was checked and what was found, or `n/a` with
  why.
- Findings: one line each, most severe first, Critical, Important or
  Minor, with `<repo>/<path>:<line>`; or `none`. A light change gives
  Critical and Important only. `verdict: fix` while any Critical or
  Important finding is open, else `pass`.
- A fix round's review covers the fix diff only and says of each finding
  it carries whether it is closed or open.
- **Verify results**, when the review verifies, are front-matter keys. A
  result is `pass`, `fail`, `not-run (cap <n> s)`, `harness-error`,
  `not-selected` or `superseded by <key>`. Whether they are green is the
  process's rule ("Tests and verify"). Failures are summarized in the
  body; logs appear only as space-relative paths or URLs.
- `quality:` gives each spec check as `Q<n>` and each standards entry's
  check as `S<n>` (the standards' definition, "Checks"), `not-selected`
  for one that applies to no repo of the spec's `repos:`. With neither,
  `quality: none-declared`.
- A mesh verify shard writes a review with `shard:` and `tests:` and the
  results of what it ran only.

## Form

```markdown
---
task: T<r>
reviews: <T<m>|change>
round: <0|k>
diff: [<repo> <sha7>..<sha7>, ...]
verdict: <pass|fix>
# When it verifies:
commit_set: {space: <sha7>, <repo>: <sha7>, ...}
env: <environment class>   # where it ran; a local run gives its node's class
selection: <targeted|full>
touched: [<repo>:<path>, ...]
scenarios: {R<n>.S<m>: <result>, ...}
regression: {<change>/<test>: <result>, ...}
unit: {<repo>: <pass|fail|none-present>}
at_base_fail: {<repo>: [<test id>, ...]}
at_base_from: <review file name|this>
quality: {Q<n>: <pass|fail>, S<n>: <pass|fail|not-selected>}   # or none-declared
suggestions: {T<n>.TS<k>: <result>}
wall_time_s: <integer>
# A mesh verify shard only:
shard: <shard id>
tests: [<test>, ...]
---

## <first point of "What you look for">
<what was checked, what was found>

## <next point>
...

## Findings
- <Critical|Important|Minor> <repo>/<path>:<line> <text>

## Failures
### <result key> <fail|not-run (cap <n> s)|harness-error>
- summary: <what failed, against which expectation from the spec>
- log: <space-relative path or URL>
```
