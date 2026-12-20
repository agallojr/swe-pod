# Ledger: <id>

<!--
Record: changes/<id>/ledger.md, the change's log (PROCESS.md §11): one
fenced block, one event per line as <UTC> <event>, <UTC> being
YYYY-MM-DDTHH:MMZ, appended in time order and never edited. Continuation
lines are indented 18 spaces. The block below lists the event forms; a new
ledger's block starts empty. <status> is DONE, DONE_WITH_CONCERNS, BLOCKED
or NEEDS_CONTEXT. <cap> in a fix-round line is 2 for light, 3 for full. A
ruling on the findings still open at a task's cap begins
"Ruling: T<n> open findings", the form STATUS.md reads as closing them. The
spec round, no-live-node and withdrawn lines are mesh forms (MESH.md).
Machines appear only as environment classes. Delete this comment.
-->

```
<UTC> spec round <n> -> <local|mesh> (<env class|any>)
<UTC> spec approved by <handle>
<UTC> approval reopened for <Rn>[, <Rm>]; held T<a>[, T<b>]
<UTC> size <old> -> <new> by <handle>
<UTC> plan skimmed by <handle>
<UTC> go by <handle>; branches change/<id>: <repo> <sha7>[, <repo> <sha7>]
<UTC> dispatch T<n> -> <role> (<local|mesh>, <env class>)[, base <repo> <sha7>]
<UTC> T<n> <status>[, <repo> <sha7>..<sha7>][, unit <p>/<n> pass]
<UTC> T<n> review: <spec ok|spec issues>; <k> <Severity>[, <k> <Severity>]
<UTC> T<n> review r<k>: <spec ok|spec issues>; <k> <Severity>[, ...]
<UTC> T<n> fix round <r>/<cap>: <a> addressed, <o> open, <sha7>..<sha7>
<UTC> T<n> at base: <test name> fail (<reason>)[, ...]
<UTC> T<n> returned to test: <test name> passed at base
<UTC> T<n> harness error: <test name>, attempt <k>/2, stopped at <where>
<UTC> T<n> cost: <s> s; estimate <s> s
<UTC> T<n>.TS<k> -> test: covers <risk>
<UTC> T<n>.TS<k> -> review
<UTC> T<n>.TS<k> outcome: <tested <test name>|declined: <reason>>
<UTC> ask: <handle> before T<n>: <run>; <reason>
<UTC> T<n> not dispatched: <run>; <reason>, no operator present
<UTC> T<n> not dispatched: no live <class> node
<UTC> T<n> withdrawn: <why>; on <handle>'s word
<UTC> Ruling: <what>; <why>; <cost if wrong>
                  <continuation of the line above, indented 18 spaces>
<UTC> Ruling: T<n> open findings parked: <which>; <why>; <cost if wrong>
<UTC> merged change/<id>: <repo> <sha7>[, <repo> <sha7>] by <handle>
<UTC> filed <space path>[, ...]
<UTC> refused <space path>: <profile|reference|id|lane>
```
