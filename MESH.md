# SWE Pod on the agent mesh

Rules a pod adds when some of its roles run on agent-mesh nodes, or when
its spec author is a subagent or a mesh agent. Everything else is
`PROCESS.md`; these rules loosen none of it. Pod roles are not node roles:
any node of the environment class a task names runs it as the task's
`pod_role`, whatever roles its own setup lists. `<REPO>` is the bus root;
`mesh-stale.sh` is agent-mesh's `skills/mesh-check/mesh-stale.sh`,
`mesh-post.sh` and `mesh-withdraw.sh` are in its `skills/mesh-post/`, and
`mesh-follow-main.sh` in its `skills/mesh-on/`. Run
`git -C <REPO> pull -q --ff-only` (read only, ungated) before every
`mesh-stale.sh` check here.

## 1 Placement

`placement:` in `pod.yaml` sets where each role runs, one role per line,
`local` or an environment class matching `^[a-z0-9][a-z0-9-]*$`, never a
hostname or agent id:

```yaml
placement:
  build: local
  review: linux-server   # the whole-change review runs verify
claim_bound_s: 2700    # s a mesh task may stay unclaimed before the lead reports it
```

- A role with no entry runs local; the lead says so once per session. No
  `placement:` means every role local, with no message.
- A planning instruction that governs a task wins over the placement; the
  review task's `verify:` gives the class that wins (the plan's
  definition).
- The human sets the placement and may change it at a stage boundary. When
  they set one, run `mesh-stale.sh <REPO> --live <class>` for each class and
  say `No live <class> node is registered for <role>.` for each with 0.
- Single seat with no mesh, a role placed on a class runs local on the
  human's yes.

## 2 Dispatching a mesh task

- **A live node first.** Before each mesh dispatch, run
  `mesh-stale.sh <REPO> --live <class>`. With 0, post nothing and ask
  `No live <class> node is registered. Run T<n> local, or wait?`.
- **Post** only when your swe-pod checkout is clean and its HEAD is the tip
  of origin's `main`, with
  `mesh-post.sh --to class:<class> --pod-role swe.<role> --project proj:<name>
  --timeout-min <m>`, `<m>` 120 or the longer one the spec's planning
  instructions set; add `--git-grant <repo>:change/<id>` for a build or
  doc task. The Context names the role definition (relative to the bus
  root), the plan (relative to the space) and the task id, the round, the
  space commit that holds the plan with its dispatch line, the commit set
  under test and `swe-pod: <full sha>` (your HEAD), each on its own line. The Goal starts with this check,
  `<bus root>` being the executor's, then tells it to read the role
  definition and name the sha in its result:

  ```
  Compare `git -C <bus root>/swe-pod rev-parse HEAD` with <sha>. If they
  differ, wait 300 s (two `sleep 150` calls) and compare again: the
  poller's scan updates swe-pod.
  If they still differ, report BLOCKED naming both shas and run nothing.
  Never move the swe-pod checkout yourself.
  ```

  A node's scan keeps swe-pod on `main` at origin's tip. On a BLOCKED
  whose executor sha descends from yours, run
  `mesh-follow-main.sh <REPO> swe-pod` and repost once with the new sha,
  recording both dispatch lines. Any other BLOCKED means that node's
  checkout is detached, dirty or behind: for the human on that node.

  The executor of a task with a `pod_role:` runs on Opus (`PROCESS.md` §3),
  whatever model the node's other executors use.
- **Progress.** Record the dispatch in the plan as `mesh, <class>`.
- **Git grant.** A mesh executor writes no git except under a grant, which
  lets it push only `change/<id>` of the one repo its task touches. The
  claiming node grants by the task's `pod_role` alone, and refuses a grant
  for a change whose spec has no `approved:` line. A granted task works in
  "the checkout your task gives you", never a path. Any other task that
  runs or reads code clones or fetches exactly the repos and shas its
  dispatch line names into its staging folder, read only: the one git the
  executor's standing prompt allows without a grant.
- **Results.** A mesh agent returns the docs it wrote under `files:` in its
  task result, each with its space-relative path and sha256, text only, at
  most 1048576 bytes each, and its plan lines in the result's body; it
  never writes the plan. Check every result, append its lines to the
  plan's Progress, and file both through the space's librarian.
- **Wait.** At the post, arm a Monitor that runs
  `git -C <REPO> fetch -q origin` every 90 s and fires when
  `status/<task id>.json` on `origin/main` is terminal; the result is
  `outbox/<agent id>/<task id>-result.md`, its files in its `-files/`.
  A `blocked` the poller wrote before `running` has no result: its reason
  is the status's `error`; tell the human. The executor's own BLOCKED
  arrives as `done` or `failed`, BLOCKED in the result body.

## 3 Lost tasks

Whenever you resume (a plan line lands, a Monitor fires, or the human
writes), run
`mesh-stale.sh <REPO> --lost --project proj:<name> --bound <claim_bound_s>`
(2700 s when unset). Tell the human each `UNCLAIMED` or `ORPHANED` task by
task and role. On their word run `mesh-withdraw.sh <task id>`; only on
`WITHDRAWN` or `CANCEL SENT` resend it, local or mesh, as they say; on
`TAKEN` or `ENDED` resend nothing and act on its status; on `HELD` (its
node is polling) wait for it; on anything else (`UNKNOWN`, `NOT YOURS`,
`PUSH FAILED`, `REFUSED`) resend nothing and give the human the line.
Withdraw and resend a task once at most. Record
`T<n> withdrawn: <why>; on <handle>'s word`, then the resend's dispatch
line. A resent build task counts as the same builder; its dispatch starts
from the branch head `git ls-remote` shows.

The mesh cannot interrupt a running task: to stop one, withdraw it; to
stop it now, the human on that node must.

## 4 Shards

A task whose work divides may be split into shards run in parallel, local
and mesh together: build shards take disjoint files, verify shards
disjoint tests.

- The plan names each shard as its own entry, `### T<n>a <title>`, with its
  own `after:` and `touches:`, and says how the work divides.
- The lead files every shard's dispatch line before starting any. The
  commit that files them is the shards' space commit; with the branch
  heads it is their commit set, given to every shard.
- Each verify shard writes a review with `shard:` and `tests:` and the
  results of what it ran only (the review's definition).
- The shards are green together when each shard's newest review is at the
  current commit set, none gives a failing result, and together they cover
  everything verify must give a result for. A shard whose review is out of
  date runs again; if the commit set moved, every shard is dispatched and
  runs again.

## 5 Relayed spec

When the human asks for the spec "in a subagent" or "on the mesh", the
session is the lead from the start and relays, round by round:

1. Start the spec with its header and its Exchange section (the spec's
   definition), holding the human's request, and append every exchange
   there verbatim.
2. Each round, file the spec and start the spec author: a `swe-spec`
   subagent (a tab where `PROCESS.md §9` opens tabs), or a mesh task with
   `pod_role: swe.spec` whose Context names the spec, its space commit and
   the repos. The round's Exchange heading says where it ran.
3. A round returns one message for the human and never waits for a reply.
   Give it to the human verbatim, with nothing of your own added, append the
   reply, and start the next round.
4. The human approves to you first-hand. Record the spec's approval from
   their words. A spec author never records approval on a relayed word.
