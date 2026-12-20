# T<n> brief

- change: <id>
- task: T<n>
- role: test

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for a test task (PROCESS.md §8):
blind tests, a full change's verify, or one failure routed to a fresh test
agent. It holds no implementation body, diff, builder report or build step.
In a light change, which has no plan, the lead writes the Interface
contract and Test map sections itself. Replace every <placeholder>, then
delete these comments. The last line stays exactly as written.
-->

## Task
<the plan entry, verbatim; in a light change the lead's entry>

## Failure
<!-- A test agent dispatched for one failure only; otherwise leave out. -->
- <disputed test|harness error|flaky result>: <test name>
- as recorded: <the ledger line, or the report's Disputed test: line,
  verbatim>

## Spec
changes/<id>/spec.md

## Interface contract
<the plan's interface contract, verbatim; in a light change the public
surface under test>

## Global constraints
<the plan's global constraints, verbatim; in a light change the spec's
planning instructions, verbatim; or none>

## Test map
<the plan's test map and expensive runs, verbatim; in a light change one
row per scenario to test, and each agent- or live-class run with caps and
expected wall time in s:>
| Scenario | Test | Class | Expected (s) | Keep |
|---|---|---|---|---|
| R<n>.S<m> | test_R<n>_S<m>_<slug> | <script|agent|live> | <s> | <keep|not kept: <reason>> |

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
