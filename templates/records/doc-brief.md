# T<n> doc brief

- change: <id>
- task: T<n>
- role: doc
- repo: <repo>[, <repo>]

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for a doc task (PROCESS.md §6,
"Writer"). Replace every <placeholder>, then delete these comments.
-->

## Task
<the doc task's plan entry, verbatim>

## Inputs
- spec: changes/<id>/spec.md
- <repo>: change/<id> at <sha7>, in the worktree your prompt gives
- user-visible requirements: <R<n>, ...>, each with its text from the spec

## Standards
<each standards.md entry with area: docs, as recorded there; or none
recorded, and the writer follows its role's default tone>

## Result goes to
- docs: commits on change/<id> in <repo>, trailers Change: <id> and
  Task: T<n>, pushed
- report: changes/<id>/tasks/T<n>-report.md
