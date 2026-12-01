# T<n> brief

- change: <id>
- task: T<n>
- role: test

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for a test-writing task, and for
the one test task of a small or trivial change, whose ## Task lists the
blind tests to write, then verify with its commit set and environment class
(a verify-only brief when there is nothing to write). It holds the spec
path, the interface contract, the global constraints, the test map and the
space's test standards, and no implementation body, diff, builder report or
build-task step. Replace every <placeholder>, then delete these comments.
The last line stays exactly as written.
-->

## Task
<this test task's own plan entry, verbatim>

## Spec
changes/<id>/spec.md

## Interface contract
<the plan's interface contract, verbatim>

## Global constraints
<the plan's global constraints, verbatim, operator decisions included; for a
terse plan, which has none: none in the plan; the spec is the source>

## Test map
<the plan's test map, verbatim>

## Standards
<each tests entry of the space's standards.md, as recorded there: its text,
or its reference; or none recorded>

## Start from
- base commit set: {space: <sha7>, <repo>: <sha7>, ...}
- commit set under test: {space: <sha7>, <repo>: <sha7>, ...}

## Suggestions
<!--
The suggestions task only; leave this section out of every other test-writing
brief. Each suggestion carries its for-the-tester part alone, in spec terms.
-->
### T<n>.TS<k> <title>
- for the tester: <the requirement or scenario at risk, the input, and the
  failure the builder expects>

## Result goes to
<!--
Keep the lines that apply to this task. Every test task keeps the report line.
-->
- tests: changes/<id>/tests/
- at base: each new test's result at the base commit set, with its reason,
  for the ledger
- evidence: changes/<id>/evidence/<YYYYMMDDTHHMMZ>.md (a verify task)
- report: changes/<id>/evidence/<YYYYMMDDTHHMMZ>-T<n>-report.md

Do not read plan.md, ledger.md, any other brief, report or review, or any code-repo diff or implementation body.
