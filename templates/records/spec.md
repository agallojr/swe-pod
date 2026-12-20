# <id>: <one-sentence intent>

- size: <light|full|spike>
- owner: <handle>
- repos: [<repo>, ...]
- supersedes: []

<!--
Record: changes/<id>/spec.md (PROCESS.md §5, "Write the spec").
supersedes lists qualified ids, <change>/R<n>. State lines join the header
when their event happens:
- approved: <handle> <YYYY-MM-DDTHH:MMZ>
- integrated: <handle> <YYYY-MM-DDTHH:MMZ>
- abandoned: <handle> <YYYY-MM-DDTHH:MMZ> <reason>
Replace every <placeholder>, then delete these comments.
-->

## Why
<the problem this solves, in the human's words>

## Scope
In: <what this change covers>
Out: <what it leaves alone>

## Requirements
<!-- The risk line is at risk: <reason>, or low; with none it is low. -->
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
- P<n>: <how the human wants the work run>

## Approaches
<the two or three ways considered, their tradeoffs, the one picked and why>

## Open calls
- Size: <light|full|spike>, <the reason in one line>; confirm or name another
- <a default the author chose, for the human to check>
