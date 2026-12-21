# Doc: the code

The deliverable. The pod says nothing about what code looks like beyond
the standards it is held to and where it goes.

- **Lives in:** the code repos `pod.yaml` names, on `change/<id>` until
  merged. Unit tests and reference docs (docstrings, API docs, `--help`)
  ship with it. A project whose deliverable is not code has a deliverable
  repo under the same rules.
- **Written by:** builders. Each commit carries the trailers
  `Change: <id>` and `Task: T<n>`.
- Never in a code repo: a pod doc other than code, tests and user docs.

## Standards

The space's `standards.md` lists every standard code, tests and docs are
held to, and is where the operator's guidance enters the work. The lead
surveys it at setup, or at the first pod in a space whose `standards.md`
has no `- surveyed:` line:

- the operator's loaded guidance, by file, section and sha where it has
  one, else verbatim;
- each code repo's own instruction, contributor, linter, formatter and
  test-runner files, by reference;
- for an area with none, its community standard (PEP 8 for Python) as
  `default, unconfirmed`, until the human confirms it.

Builders meet the entries that bear on their repo; reviewers cite them as
`S<n>`. The operator's limits (git gate, solver-run fence, budget policy)
are not standards: they bind every session as the guidance itself.

```markdown
# Standards: proj:<project>

- surveyed: <handle> <YYYY-MM-DDTHH:MMZ>

### S<n> <title>
- area: <code|tests|docs|other>
- applies to: <all|a repo|a language|a path>
- source: <repo>:<path>@<sha7> | <URL> | verbatim, from the operator's guidance
- status: <found|default, unconfirmed|default, confirmed by <handle>>
<for a verbatim source, the text that bears on the work>

## Not found
- <each area with none, what was looked for, any default suggested>
```
