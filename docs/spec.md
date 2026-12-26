# Doc: the spec

What one change is for, and an enumeration of what it must do: its
requirements, each with scenarios, its quality checks and how the human
wants the work run. Every other doc of the change traces to it.

- **Path:** `changes/<id>/spec.md`. The id is verb-led kebab-case
  (`add-vqls-backend`).
- **Written by:** the spec author, with the human. The lead adds the state
  lines it owns (below) and, for a relayed spec, the Exchange.
- **Read by:** every role.

## Rules

- One behavior per requirement, one SHALL or MUST, observable by someone
  who never saw the code. No class names or library choices: those are the
  design's.
- At least one scenario per requirement, covering error and edge cases, not
  only the happy path. Every number carries its unit, tolerance and the
  convention it depends on.
- A requirement is at risk when a fault in it would be costly or show only
  late: `- risk: at risk: <reason>`. Anything else, or no risk line, is low.
- Ids are local (`R1`, `R1.S1`, `Q1`, `P1`) and qualified outside the spec
  (`add-vqls-backend/R1.S1`). Requirements of integrated specs this change
  alters go under `supersedes`. A fix that restores behavior an integrated
  spec already requires may cite that requirement instead of a new one.
- `issues` lists the ids of the space's open issues the change takes up
  (`docs/issue.md`); none, the line is left out. At integrate the lead
  closes them and moves them to `issues/archive/` (`PROCESS.md` §10).
- A light spec keeps Why, Requirements and Open calls, and the other
  sections only when they carry something. A short design may sit in the
  spec as its `## Design` section (the design's definition).
- A spike exists to learn, so its spec keeps Why, a `## Question`
  section and Open calls, and no Requirements, scenarios or quality
  checks. The Question says what the spike must find out, what answer
  would settle it, and the limit on its effort (a time or a run budget);
  the write-up answers it.
- State lines join the header when their event happens, each on the
  human's word:
  - `- approved: <handle> <YYYY-MM-DDTHH:MMZ>`: the go;
  - `- integrated: <handle> <YYYY-MM-DDTHH:MMZ>`;
  - `- abandoned: <handle> <YYYY-MM-DDTHH:MMZ> <reason>`; a spike ends
    with `spike, written up in notes/<record>` as its reason, on the
    lead's own word once that note is filed (`PROCESS.md §3`).
- An edit to Requirements after approval reopens approval for that edit
  only.

## Form

```markdown
# <id>: <one-sentence intent>

- size: <light|full|spike>
- owner: <handle>
- repos: [<repo>, ...]
- supersedes: [<change>/R<n>, ...]
- issues: [<issue id>, ...]

## Why
<the problem this solves, in the human's words>

## Scope
In: <what this change covers>
Out: <what it leaves alone>

## Question
<a spike only, instead of Requirements and Quality: what it must find
out, what answer would settle it, and its effort limit>

## Requirements
### R<n> <title>
<the system> SHALL <one observable behavior>.
- risk: <at risk: <reason>|low>

#### R<n>.S<m> <title>
- GIVEN <the starting state>
- WHEN <the action>
- THEN <the observable result, with units and tolerances>

## Quality
### Q<n> <title>
- check: <what is run, on what>; passing is <what passing means>

## Planning instructions
- P<n>: <how the human wants the work run, in their words>

## Open calls
- Size: <light|full|spike>, <the reason in one line>; confirm or name another
- <each default the author filled in, for the human to check>

## Exchange
<!-- A relayed spec only: the human's request, then every exchange with
the spec author, verbatim, in time order. -->
### <YYYY-MM-DDTHH:MMZ> human
<the human's words>
### <YYYY-MM-DDTHH:MMZ> spec author, round <n>
<the spec author's message>
```
