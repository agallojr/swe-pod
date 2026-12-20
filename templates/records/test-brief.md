# T<n> brief

- change: <id>
- task: T<n>
- role: test

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for a blind-test task or a full
change's verify (PROCESS.md §8). It holds no implementation body, diff,
builder report or build step. In a light change, which has no plan, give
the scenarios to test and the public surface in place of the test map and
interface contract. Replace every <placeholder>, then delete these
comments. The last line stays exactly as written.
-->

## Task
<the plan entry, verbatim>

## Spec
changes/<id>/spec.md

## Interface contract
<the plan's interface contract, verbatim>

## Global constraints
<the plan's global constraints, verbatim>

## Test map
<the plan's test map and expensive runs, verbatim>

## Standards
<each tests entry of standards.md, as recorded there; or none recorded>

## Start from
- base: <repo> <sha7>, ...; space <sha7>
- under test: <repo> <sha7>, ...; space <sha7> (verify)

## Suggestions
<!-- Only for routed suggestions: the for-the-tester part alone. -->
### T<n>.TS<k> <title>
- for the tester: <the requirement at risk, the input, the failure expected>

## Result goes to
- tests: changes/<id>/tests/, each run at base with its result for the ledger
- evidence: changes/<id>/evidence/<YYYYMMDDTHHMMZ>.md (verify)
- report: changes/<id>/evidence/<YYYYMMDDTHHMMZ>-T<n>-report.md

Do not read plan.md, ledger.md, any other brief, report or review, or any code-repo diff or implementation body.
