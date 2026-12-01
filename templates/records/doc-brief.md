# T<n> doc brief

- change: <id>
- task: T<n>
- role: doc
- repo: <repo>[, <repo>]

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for the doc task of a medium or
large change with a user-visible requirement (PROCESS.md §4, §5 "Docs"). The
writer works from the spec, the docs and the code at the branch head, so
this brief gives their paths and heads and nothing of the build. The same
brief serves local and mesh dispatch. Replace every <placeholder>, then
delete these comments.
-->

## Task
<the doc task's plan entry, verbatim>

## Inputs
- spec: changes/<id>/spec.md
- <repo>: branch change/<id> at <sha7>, the branch head
- user-visible requirements: <R<n>, ...>, each with its text copied from
  the spec

## Standards
<each entry of the space's standards.md with area: docs, quoted as recorded
there: its text, or its reference; or none recorded, and the writer follows
its role's default tone>

## Result
- docs: commits on change/<id> in <repo>, trailers Change: <id> and
  Task: T<n>, pushed
- report: changes/<id>/tasks/T<n>-report.md
