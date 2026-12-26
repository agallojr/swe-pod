# Doc: the issue

One known item of work in a Project Space that no change has satisfied: a
bug, a gap, a wish, or what a change left outstanding. The space's
`issues/` folder is its list of known work (`PROCESS.md` §11).

- **Path:** `issues/issue-<UTC>-<4 hex>-<slug>.md`, `<UTC>` as
  `YYYYMMDDTHHMMZ`, the minute it is opened, `<4 hex>` random, `<slug>`
  kebab-case from the title. Once a change has taken it up or satisfied
  it, the same file name under `issues/archive/`.
- **Written by:** anyone, through the librarian: the human, the lead, or
  any agent asked to file one. No pod is needed to open one. The lead
  closes, moves and sweeps issues at integrate (`PROCESS.md` §10).
- **Read by:** the human and the spec author choosing the next change; the
  spec author, for the issues a change takes up; anyone asked "where are
  we?".

## Rules

- One item per issue, one issue per file. An item too big for one change
  is split into issues that each fit one.
- `id:` is the file name up to the slug, `issue-<UTC>-<4 hex>`.
- `status:` is `open` or `closed`. `change:` names the change that took it
  up, once one has; an abandoned change clears it. A closed issue's last
  Progress line says what closed it: the change that satisfied it, the
  ordinary work that settled it, or why it was dropped.
- An open issue is edited in place. It moves to `issues/archive/` only in
  a change's integrate commit, closed. It is never deleted.
- What a change leaves outstanding becomes a new issue, `related:` to the
  issue it came from, if any, and its Progress naming the change.
- Shareable profile: actors are handles, machines are environment classes,
  paths are space-relative or URLs.

## Form

```markdown
---
schema_version: 1
id: issue-<UTC>-<4 hex>
title: "<one line: what is wrong or wanted>"
category: issues
status: open
change: <change id, once one takes it up>
related: [<record ids>]
tags: [<subject>, ...]
submitted_by: <handle>
authored_by: <handle or model>
discovered_on: <YYYY-MM-DD>
---

# <title>

## What
<the problem or the wish, and why it matters>

## Evidence
<what shows it: runs, commits, records, as space-relative paths or URLs>

## Done when
<what would satisfy it, checkably>

## Progress
- <YYYY-MM-DD> <handle>: opened
```
