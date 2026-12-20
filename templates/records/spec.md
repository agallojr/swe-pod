# <id>: <one-sentence intent>

- size: <light|full|spike>
- owner: <handle>
- repos: [<repo>, ...]
- supersedes: []

<!--
Record: changes/<id>/spec.md (PROCESS.md §5). <id> is verb-led kebab-case.
size is the one the ask named, or the author's suggestion in Open calls for
the human to confirm. supersedes lists the qualified ids (<change>/R<n>) of
integrated requirements this change alters. A light spec keeps Why,
Requirements and Open calls, and the other sections only when they carry
something. State lines are added to the header when their event happens:
- approved: <handle> <YYYY-MM-DDTHH:MMZ>
- integrated: <handle> <YYYY-MM-DDTHH:MMZ>
- abandoned: <YYYY-MM-DDTHH:MMZ> <reason>
Replace every <placeholder>, then delete these comments.
-->

## Why
<the problem this solves, in the human's words>

## Scope
In: <what this change covers>
Out: <what it leaves alone>

## Requirements
<!--
One behavior per requirement, one SHALL or MUST, observable by someone who
never saw the code. Scenarios cover error and edge cases too; every number
carries its unit, tolerance and convention. Add the risk line only when a
fault would be costly or show late; with none it is small.
-->
### R<n> <title>
<the system> SHALL <one observable behavior>.
- risk: at risk: <reason>

#### R<n>.S<m> <title>
- GIVEN <the starting state>
- WHEN <the action>
- THEN <the observable result, with units and tolerances>

## Quality
### Q<n> <title>
- check: <what is run, on what>; passing is <what passing means>

## Planning instructions
- P<n>: <how the human wants the work run>

## Approaches
<the two or three ways considered, their tradeoffs, the one picked and why>

## Open calls
- Size: <light|full|spike>, <the reason in one line>; confirm or name another
- <a default the author chose, for the human to check>
