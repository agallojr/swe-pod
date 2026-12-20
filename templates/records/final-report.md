# <id>: final report

- change: <id>
- spec: changes/<id>/spec.md
- latest evidence: ev-<YYYYMMDDTHHMMZ>

<!--
Record: changes/<id>/report.md, filed at integrate and given in chat
(PROCESS.md §10). Replace every <placeholder>, then delete these comments.
-->

## Scenarios
| Scenario | Test | Result | Evidence id |
|---|---|---|---|
| R<n>.S<m> | <test name, or T<n> done-when> | <pass, fail or not-run> | ev-<YYYYMMDDTHHMMZ> |

## Rulings
<!-- Every Ruling: line in the ledger, verbatim; none if there are none. -->
- <YYYY-MM-DDTHH:MMZ> Ruling: <what>; <why>; <cost if wrong>

## Parked findings
- T<n> <Severity> <repo>/<path>:<line> <text>: <parked by the ruling at <UTC>>

## Test suggestions
- T<n>.TS<k> <title>: <tested <test name>, or declined: <reason>>

## Branches
| Repo | Branch | Head |
|---|---|---|
| <repo> | change/<id> | <sha7> |

## Expensive runs
<!-- Each agent- or live-class run; none if there were none. -->
| Run | Estimate (s) | Actual (s) |
|---|---|---|
| <run> | <s> | <s> |

## Tests kept
<!-- By the Keep column of plan.md's test map, or with no plan of the
light test brief's. -->
- kept: <test name>: <reason>
- not kept: <test name>: <reason>
- moved out: <test name>: <superseded by <change>/<Rn>>
