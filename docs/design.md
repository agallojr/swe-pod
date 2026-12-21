# Doc: the design

How the change will meet its spec: the ways considered, the one picked,
and the public surface tests drive. The spec says what; the design says
how, as far as anyone outside the code needs to know.

- **Path:** `changes/<id>/design.md`, or, when it is short, a `## Design`
  section of the spec with the same subsections.
- **Required:** in a full change, and in any change with blind tests (they
  need its Interface). Otherwise optional; a spike has none.
- **Written by:** the spec author, with the human, or the planner when the
  human asks for one.
- **Read by:** every role. The test agent reads it for the Interface.

## Rules

- Approaches: the two or three real ways, their tradeoffs, the one picked
  and why.
- Interface: the public surface tests drive, exactly: signatures with
  types, CLI flags, file formats, output fields, names. Nothing behind it.
- Constraints: units, tolerances, version floors and anything else every
  task must hold to. The spec's planning instructions stay in the spec.
- A design longer than the code it describes has written the code instead.

## Form

```markdown
# <id>: design

## Approaches
<the ways considered, their tradeoffs, the one picked and why>

## Interface
<the public surface tests drive>

## Constraints
<units, tolerances, version floors; or none>
```
