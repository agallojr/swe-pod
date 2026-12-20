---
task: T<n>
diff: <repo> <sha7>..<sha7>
verdict: pass|fix
---
<!--
Record: changes/<id>/tasks/T<n>-review.md (PROCESS.md §7). The
whole-change review uses this form under its own task number, one diff:
line per repo. verdict is fix while any Critical or Important finding is
open. In a light change, report Critical and Important only. Replace every
<placeholder>, then delete these comments.
-->

## Spec compliance
- missing: <what the brief asks for that the diff lacks, or none>
- extra: <what the diff adds that the brief does not ask for, or none>
- misread: <where the diff reads the brief or spec differently, or none>

## Quality
- structure: <notes>
- error handling: <notes>
- tests: <whether they check real behavior, and whether each scenario with
  no blind test is exercised by a builder's test>

## Findings
<!-- One line per finding, most severe first; or none. -->
- <Critical|Important|Minor> <repo>/<path>:<line> <text>
