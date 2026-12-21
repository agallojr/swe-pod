# Doc: the code

The deliverable. The pod says nothing about what code looks like beyond
the standards it is held to (`docs/standards.md`) and where it goes.

- **Lives in:** the code repos `pod.yaml` names, on `change/<id>` until
  merged. Unit tests and reference docs (docstrings, API docs, `--help`)
  ship with it. A project whose deliverable is not code has a deliverable
  repo under the same rules.
- **Written by:** builders. Each commit carries the trailers
  `Change: <id>` and `Task: T<n>`.
- Never in a code repo: a pod doc other than code, tests and user docs.

## Standards

The code, its tests and its docs are held to the space's standards. Their
levels, survey, staleness check, checks and amendments are the standards'
definition, `docs/standards.md`, and swe-pod's own product standards are
in it.
