# Doc: the test plan

An enumeration tied to the spec: one row per scenario, saying what checks
it, what that costs and whether the check is kept. Verify runs from it,
and the reviewer checks coverage against it.

- **Path:** `changes/<id>/test-plan.md`. The space's regression suite has
  its own at `tests/test-plan.md`, same columns, ids qualified
  (`<change>/R1.S1`, `<change>/<test>`).
- **Written by:** whoever writes the plan, with it. At integrate the kept
  rows move to `tests/test-plan.md`; a superseded requirement's rows move
  out with its tests.
- **Read by:** every role.
- Not for a spike.

## Rules

- Every scenario of the spec has a row. Test is one of:
  - `test_R<n>_S<m>_<slug>`: a blind test, for an at-risk requirement whose
    expected result can be derived without the code (the process, "Tests
    and verify");
  - `unit`: the builder's unit tests, which the reviewer checks exercise
    the scenario;
  - `T<n> done-when`: the build task's done-when check.
- Class: `script` (starts no agent session), `agent` (starts one) or
  `live` (drives an interactive session or a running node).
- Expected (s): wall time in s. Every check over 60 s has Caps
  (iterations, wall time in s); `none` otherwise.
- Reads: the files the test reads, `<repo>:<path>`, a folder standing for
  all under it. Targeted regression selection picks a script-class test
  whose Reads the change's diff touches.
- Keep: `keep` for a blind test that joins the regression suite at
  integrate, else `not kept: <reason>`.
- Expensive runs lists every agent- or live-class run with its caps,
  expected wall time in s and spend in USD where known. A run not listed
  needs the operator's ask.

## Form

```markdown
# <id>: test plan

| Scenario | Test | Class | Expected (s) | Caps | Reads | Keep |
|---|---|---|---|---|---|---|
| R<n>.S<m> | test_R<n>_S<m>_<slug> | script | <s> | <caps|none> | <repo>:<path> | keep |
| R<n>.S<m> | unit | script | <s> | none | <repo>:<path> | not kept: a builder's test |

## Expensive runs
| Run | Class | Task | Caps | Wall time (s) | Spend (USD) |
|---|---|---|---|---|---|
| <run> | <agent|live> | T<n> | <caps> | <s> | <USD|unknown> |
```
