# T<n> doc brief

- change: <id>
- task: T<n>
- role: doc
- repo: <repo>[, <repo>]

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for the doc task of a full change
with a user-visible requirement (PROCESS.md §6, "Writer"). The writer works
from the spec and the code at the branch head, never the builders' reports,
so this brief gives paths and heads and nothing of the build. Replace every
<placeholder>, then delete these comments.
-->

## Task
<the doc task's plan entry, verbatim>

## Inputs
- spec: changes/<id>/spec.md
- <repo>: branch change/<id> at <sha7>
- user-visible requirements: <R<n>, ...>, each with its text from the spec

## Standards
<each standards.md entry with area: docs, as recorded there; or none
recorded, and the writer follows its role's default tone>

## Result goes to
- docs: commits on change/<id> in <repo>, trailers Change: <id> and
  Task: T<n>, pushed
- report: changes/<id>/tasks/T<n>-report.md
