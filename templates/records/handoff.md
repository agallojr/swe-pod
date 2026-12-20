# Handoff: <change id>, <YYYY-MM-DDTHH:MMZ>

- from: <handle>/<role>
- to: <handle>/<role>

<!--
Record: handoffs/<YYYYMMDDTHHMMZ>-<change id>.md, written at a stage
boundary (PROCESS.md §12). Mark done only what has evidence. The receiver
reruns the latest verify before building on it. Replace every
<placeholder>, then delete this comment.
-->

## State
- change state: <proposed|approved|building|verified>
- done, with evidence: <task or result>: <evidence id, sha7 or space path>
- branches: <repo> change/<id> at <sha7>[, ...]
- latest evidence: ev-<YYYYMMDDTHHMMZ>, <green|not green>

## Half-done
- T<n>: <what exists, at which sha7, and what remains>

## Open questions
- <question>: <who can answer it>

## Next step
<the verify to rerun, then the one request that continues the work>
