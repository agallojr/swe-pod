# Doc: the standards

What a project's code, tests and docs are held to, and where the
operator's guidance enters the work: one entry per standard, each citing
the source it rests on, some carrying a check that verify runs. This file
also holds swe-pod's own product standards, the lowest cited level of the
chain (below).

- **Path:** `standards.md` at the space root. The product standards are
  this file's "Product standards" section.
- **Written by:** the lead, through the space's librarian: the survey, a
  refresh after a stale report, and an entry added, changed or removed on
  the human's word. The product standards change only by a change to
  swe-pod.
- **Read by:** every role. Builders meet the entries that bear on their
  repo; reviewers cite them as `S<n>`; verify runs their checks; the test
  agent and the writer read them for tests and docs.
- The operator's limits (git gate, solver-run fence, budget policy) are
  not standards: they bind every session as the guidance itself.

## Rules

### Levels

An entry's level is read from its source:

| Level | Source in an entry | Stale when |
|---|---|---|
| 1 repo config | `<repo>:<path>@<sha7>` | the file differs between `<sha7>` and the default branch head |
| 2 operator guidance | `verbatim, from the operator's guidance, <file> "<section>" #<fp>` | the section's fingerprint now differs from `<fp>` |
| 3 product standards | `swe-pod:docs/standards.md@<sha7>, section "<section>"` | the section's text differs between `<sha7>` and the default branch head |
| 4 community default | `default, unconfirmed` or `default, confirmed by <handle>` | never |

- **Repo config** is a code repo's own instruction, contributor, linter,
  formatter and test-runner files.
- **Operator guidance** is the operator's own guidance files, the ones
  their Claude config loads that no product ships. `<file>` is the file's
  name, never its path. Agent-mesh's base guidance is a product's, not
  the operator's, and no product but swe-pod is a level: no entry cites
  agent-mesh's guidance.
- **Product standards** are this file's "Product standards" section.
- **A community default** is a common standard for an area (PEP 8 for
  Python), named with a URL in the entry's body.
- `<sha7>` is the default branch head at the survey. `<fp>` is the first
  12 hex digits of the sha256 of the section's lines, each with its
  newline, from its heading to the line before the next heading of the
  same or higher level outside fenced code, or the file's end;
  `standards.sh fp <file> "<section>"` prints it. It names no private
  content, so the space stays shareable. An edit anywhere in the section
  moves it, even outside the copied part.

**Precedence.** When two entries that bear on the same work disagree on a
rule, the one at the higher level wins: repo config, then operator
guidance, then product standards, then a community default. A repo config
binds only its own repo; elsewhere the next level speaks. So with a repo
formatter config that sets lines to 100 characters and operator guidance
that sets 88, the 100-character limit binds that repo and the
88-character limit binds every repo with no line-length config of its
own. A default the human confirmed is still a default: it never outranks
a higher level. To override a repo config the human says so, and the lead
records a Ruling.

### The survey

The lead surveys a space's standards at setup, and at a go when the space
has no `standards.md` or the file has no `- surveyed:` line outside a
comment and fenced code holding a real handle and a UTC (an unfilled
template has only its placeholder, inside its comment).
`<swe-pod>/standards.sh surveyed standards.md` answers which, `surveyed:`
(exit 0) or `unsurveyed:` (exit 1). Then, before dispatching:

1. Fetch each code repo of `pod.yaml` and read its config files; enter
   each that bears on the work, by reference at its default branch head.
2. Read the operator's guidance; copy each passage that bears on the work
   verbatim into the entry's body, citing its file, section and
   fingerprint.
3. For an area neither covers, enter the product standard on it, citing
   this file at swe-pod's default branch head and the section.
4. For an area none of these covers, enter its community default as
   `default, unconfirmed`, until the human confirms it. A higher-level
   entry added later overrides it.
5. List under "Not found" each area with no entry, what was looked for and
   any default suggested. Add `- surveyed: <handle> <UTC>`, delete the
   template's comment, and file the standards through the librarian.

Number entries `S1` upward. An id is never reused.

### At the go

At each go, before dispatching any task, the lead checks a surveyed
space's standards: after a fetch of each repo an entry cites, run

```
<swe-pod>/standards.sh stale --repo <repo>=<clone> [--branch <repo>=<branch>] \
  --guidance <file> ... standards.md
```

with a `--repo` per cited repo (swe-pod defaults to the script's own
checkout), a `--branch` per repo whose default branch is not `main`, and a
`--guidance` per operator guidance file. It prints, for each entry whose
source moved or cannot be read, one of:

```
standards stale: S<n> <title>: <source> moved
standards unchecked: S<n> <title>: <source> unreadable
```

An unchecked entry, including one whose source is in no level's form, is
treated as stale. Report each line to the human and dispatch nothing until
they say to refresh the entries or to go on as they are. A refresh
re-copies or re-cites each entry from its source as it is now, recorded as
a `standard S<n> changed` line; going on is a Ruling naming the entries.
With no line printed (exit 0), dispatch proceeds.

### Checks

An entry may carry `- check: <command>`, a shell command run from the
checkout of each repo the entry applies to, passing on exit 0. An entry
with a check names in `applies to:` the repos of `pod.yaml` it holds for,
or `all`. Verify runs each check that applies to a repo in the spec's
`repos:`, at that repo's head, and gives it as `S<n>` under `quality:`:
`pass` when it exits 0 in every such repo, else `fail`, which bars green.
A check that applies to no repo of the spec's `repos:` is not run and is
given as `not-selected`, which bars nothing. With no entry carrying a
check, `quality:` is as the spec's checks alone make it. The test plan's
caps and the budget policy bind a check as any other.

### Amendments

After the survey an entry is added, changed or removed only on the
human's word. The lead files the standards through the librarian and
records each in the change's Progress as
`standard S<n> <added|changed|removed>: <title>; on <handle>'s word`. A
new entry takes the next free `S<n>`; a removed entry keeps its heading
with one line, `- removed: <handle> <UTC>`, so its id stays taken and old
citations still resolve. A builder or reviewer who thinks a standard is
missing says so in a `concern` line; nothing is added until the human's
word.

## Form

```markdown
# Standards: proj:<project>

- surveyed: <handle> <YYYY-MM-DDTHH:MMZ>

### S<n> <title>
- area: <code|tests|docs|other>
- applies to: <all|a repo|a language|a path>
- source: <one of the Levels' forms>
- check: <command, optional>
<for an operator guidance source, the text copied; for a default, the
standard's name and URL>

### S<n> <title>
- removed: <handle> <YYYY-MM-DDTHH:MMZ>

## Not found
- <each area with none, what was looked for, any default suggested>
```

## Product standards

swe-pod's own standards, level 3: they bind where no repo config or
operator guidance speaks. A space entry cites one by section.

### Python

- PEP 8: import order, naming, layout.
- Imports at the top of the module, grouped: standard library, then
  third-party, then local. An import elsewhere needs a reason in a comment.
- Lines at most 88 characters, no trailing whitespace, and blank lines
  empty.
- Type hints on arguments and return values where they help a reader.
- A short comment at the top of each module saying what it is for; long
  per-argument docstrings only where a function is complex.
- Run through the project's own virtual environment (`./venv` or
  `.venv`), never a system Python.

### Shell

- Portable POSIX `sh` that runs unchanged with BSD and GNU tools:
  no bashisms, `set -eu`, every expansion quoted.
- A comment at the top saying what the script does, and a usage message.
- Lines at most 88 characters, no trailing whitespace.

### Markdown

- Docs and notes are Markdown, not HTML.
- Lines at most 88 characters outside tables and fenced code; no trailing
  whitespace.
- Every number carries its unit ("8.48 s", not "8.48"), and any
  convention it depends on.
- Dates and times are UTC, ISO 8601 (`2026-12-21T03:57Z`).
