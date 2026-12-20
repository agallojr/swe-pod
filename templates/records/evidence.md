---
# Record: changes/<id>/evidence/<YYYYMMDDTHHMMZ>.md, one per verify run
# (PROCESS.md §8), named by the UTC minute the run starts, or the next free
# minute when that file exists. Replace every <placeholder> and drop these
# comments.
id: ev-<YYYYMMDDTHHMMZ>
change: <id>
# Mesh shards only (MESH.md §4): id ev-<UTC>-<shard id>, file
# <UTC>-<shard id>.md, these two keys, and results only for what it ran.
shard: <shard id>
tests: [<test name>, ...]
# each repo the spec names at its branch head, any other at its default
# branch head, and the space commit
commit_set: {space: <sha7>, <repo>: <sha7>, ...}
env: <environment class>
actor: <handle>/<test|review>
# targeted or full
selection: targeted
# every file the diff from the base (PROCESS.md §8 Verify) to the head changes
touched: [<repo>:<path>, ...]
# A result is pass, fail, not-run (cap <n> s), harness-error, not-selected
# or superseded by <key>, <key> a result key of this record.
scenarios: {<Rn.Sm>: <result>, ...}
# each regression test, as <change>/<test name>, or <test name> for one
# directly in tests/; not-selected when targeted selection does not pick it
regression: {<change>/<test name>: <result>, ...}
# each spec repo's unit suite: pass when no test fails at the head that
# passed at the base; none-present when it has none
unit: {<repo>: pass|fail|none-present}
# tests failing at both base and head; leave out when there are none
at_base_fail: {<repo>: [<test id>, ...]}
# the record whose base run this one reuses, or this
at_base_from: <ev id>|this
# each Quality check of the spec; with none: quality: none-declared
quality: {<Qn>: pass|fail}
# builders' suggestion tests in changes/<id>/tests/; leave out when none
x-suggestions: {T<n>.TS<k>: <result>}
wall_time_s: <integer>
---
<!--
The body holds failure summaries only. Logs appear as space-relative paths
or URLs, never a machine path; never paste a log.
-->
## Failures
### <result key> fail
- summary: <what failed, against which expectation from the spec>
- log: <space-relative path or URL>

### <result key> not-run (cap <n> s)
- cap: <the cap that stopped it, with its value and unit>

### <result key> harness-error
- stopped at: <where the session stopped, before the test's first step>
- attempt: <k>/2
