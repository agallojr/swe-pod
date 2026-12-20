# T<n> brief

- change: <id>
- task: T<n>
- role: <build|review>
- repo: <repo>

<!--
Record: changes/<id>/tasks/T<n>-brief.md, for a build or review task
(PROCESS.md §6). A blind-test or full-change verify task uses test-brief.md,
a doc task doc-brief.md. Self-contained: the agent reads this, its role
definition and the code. In a light change this brief is the plan: ## Task
holds the entry the lead writes in the plan's task form, and the reviewer's
brief names the checks verify runs. Replace every <placeholder>, then delete
these comments.
-->

## Task
<the plan entry, verbatim; in a light change the lead's entry:
- role, repo, after, serves, risk, touches
- done when: <commands and their expected output>>

## Requirements
<each requirement and scenario the task serves, verbatim from the spec>

## Interfaces
<the interfaces the task builds to or consumes: the plan's interface
contract parts, or in a light change the public surface it touches>

## Global constraints
<the plan's global constraints, or in a light change the spec's planning
instructions, verbatim; or none>

## Standards
<each standards.md entry bearing on this repo and role, as recorded there;
or none recorded>

## Rulings
<each ledger Ruling: line bearing on this task, verbatim; or none yet>

## Verify
<!-- A light change's review brief only: the reviewer also runs verify. -->
- checks: <the done-when checks, unit suites and the spec's Quality checks>
- environment: <environment class>
- expensive runs: <each agent- or live-class run, with caps and expected
  wall time in s; or none>

## Start from
- <repo>: branch change/<id> at <sha7>
- space: main at <sha7>

## Result goes to
- code: commits on change/<id> in <repo>, trailers Change: <id> and
  Task: T<n>, pushed (build)
- report: changes/<id>/tasks/T<n>-report.md (build)
- review: changes/<id>/tasks/T<n>-review.md (review)
- evidence: changes/<id>/evidence/<YYYYMMDDTHHMMZ>.md (a light review)
