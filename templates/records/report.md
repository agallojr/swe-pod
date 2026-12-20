# T<n> report

- change: <id>
- task: T<n>
- actor: <handle>/<build|test|doc>

<!--
Record: changes/<id>/tasks/T<n>-report.md (PROCESS.md §6). A test task's
report goes in its lane, changes/<id>/evidence/<YYYYMMDDTHHMMZ>-T<n>-report.md.
A doc task's report opens with ## Docs found and ## Edited (agents/swe-doc.md).
A report is a claim; the commits and output are the evidence. Replace every
<placeholder>, then delete these comments.
-->

## Status
<DONE, DONE_WITH_CONCERNS, BLOCKED or NEEDS_CONTEXT>

## What I did
<what was built, test first>

## Files
- <repo>/<path>: <created|changed>, <what it holds>

## Test output
### <check or test name>
- command: <command>
- red: <output at base>
- green: <output at the head>

## Concerns
- <a concern, or none>
<!-- Disputing a project-level test, one line each:
Disputed test: <test name>; spec clause: <clause> -->

## Test suggestions
<!-- Optional. No code, no diff, no value the code computed. -->
### T<n>.TS<k> <title>
- for the tester: <the requirement at risk, the input, the failure expected>
- for the reviewer: <repo>/<path>:<line>, <what is fragile there>
