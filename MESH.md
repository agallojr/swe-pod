# SWE Pod on the agent mesh

Rules a pod adds when some of its roles run on agent-mesh nodes, or when
its spec author is a subagent or a mesh agent. Everything else is
`PROCESS.md`; these rules loosen none of it. Pod roles are not node roles:
any node of the environment class a task names runs it as the task's
`pod_role`, whatever roles its own setup lists. `<REPO>` is the bus root;
`mesh-stale.sh` is agent-mesh's `skills/mesh-check/mesh-stale.sh`, and
`mesh-post.sh` and `mesh-withdraw.sh` are in its `skills/mesh-post/`.

## 1 Placement

`placement:` in `pod.yaml` sets where each role runs, one role per line,
`local` or an environment class matching `^[a-z0-9][a-z0-9-]*$`, never a
hostname or agent id:

```yaml
placement:
  build: local
  test: linux-server
claim_bound_s: 2700    # s a mesh task may stay unclaimed before the lead reports it
```

- A role with no entry runs local; the lead says so once per session. No
  `placement:` means every role local, with no message.
- A planning instruction that governs a task wins over the placement.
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
  `mesh-post.sh --to class:<class> --pod-role swe.<role> --project proj:<name>`,
  adding `--git-grant <repo>:change/<id>` for a build or doc task. The
  Context names the role definition (relative to the bus root), the brief
  (relative to the space), the space commit that holds the brief, the
  commit set under test and `swe-pod: <full sha>` (your HEAD), each on its
  own line. The Goal starts with this check, `<bus root>` being the
  executor's, then tells it to read the role definition and name the sha
  in its result:

  ```
  Compare `git -C <bus root>/swe-pod rev-parse HEAD` with <sha>. If they
  differ, wait 300 s (two `sleep 150` calls) and compare again: the
  poller's scan updates swe-pod.
  If they still differ, report BLOCKED naming both shas and run nothing.
  Never move the swe-pod checkout yourself.
  ```

  A node's scan moves swe-pod to origin's tip, or to the bus's pin on a
  node that tracks pins; a BLOCKED on such a node means the pin needs a
  bump, on the human's word.

  The executor of a task with a `pod_role:` runs on Opus (`PROCESS.md` §3),
  whatever model the node's other executors use.
- **Ledger.** `dispatch T<n> -> <role> (mesh, <class>)`.
- **Git grant.** A mesh executor writes no git except under a grant, which
  lets it push only `change/<id>` of the one repo its brief touches. The
  claiming node grants by the task's `pod_role` alone, and refuses a grant
  for a change whose spec has no `approved:` line. The brief names the
  checkout as "the checkout your task gives you", never a path.
- **Results.** A mesh agent returns its files under `files:` in its task
  result, each with its space-relative path and sha256, text only, at most
  1048576 bytes each. Check every result and file it through the space's
  librarian.

## 3 Lost tasks

Whenever you resume (a record lands, a Monitor fires, or the human
writes), run
`mesh-stale.sh <REPO> --lost --project proj:<name> --bound <claim_bound_s>`
(2700 s when unset). Tell the human each `UNCLAIMED` or `ORPHANED` task by
task and role. On their word run `mesh-withdraw.sh <task id>`; only on
`WITHDRAWN` or `CANCEL SENT` resend it, local or mesh, as they say; on
`TAKEN` resend nothing. Withdraw and resend a task once at most. Record
`T<n> withdrawn: <why>; on <handle>'s word`, then the resend's dispatch
line. A resent build task counts as the same builder; its brief starts from
the branch head `git ls-remote` shows.

The mesh cannot interrupt a running task. To stop one, withdraw it; a run
that must stop now needs the human on that node.

## 4 Shards

A task whose work divides may be split into shards run in parallel, local
and mesh together: build shards take disjoint files, test shards take
disjoint tests.

- The plan names each shard as its own entry, `### T<n>a <title>`, with its
  own `after:` and `touches:`, and says how the work divides.
- The lead writes one brief per shard and files every shard's dispatch line
  and brief before starting any. The commit that files the last brief is
  the shards' space commit; with the branch heads it is their commit set,
  given to every shard.
- Each verify shard writes
  `changes/<id>/evidence/<YYYYMMDDTHHMMZ>-<shard id>.md` with `shard:` and
  `tests:` keys and results only for what it ran.
- The shards are green together when each shard's latest record is at the
  current commit set, none gives a failing result, and together they cover
  everything verify must give a result for. A shard whose record is out of
  date runs again; if the commit set moved, every shard's brief is
  rewritten and every shard runs again.

## 5 Relayed spec

When the human asks for the spec "in a subagent" or "on the mesh", the
session is the lead from the start and relays, round by round:

1. Write `changes/<id>/intent.md` from the intent template, starting with
   the human's request, and append every exchange verbatim.
2. Each round, file the intent log and start the spec author: a `swe-spec`
   subagent, or a mesh task with `pod_role: swe.spec` whose Context names
   the intent log, its space commit and the repos. Record
   `spec round <n> -> <local|mesh> (<class|any>)`.
3. A round returns one message for the human and never waits for a reply.
   Give it to the human verbatim, with nothing of your own added, append the
   reply, and start the next round.
4. The human approves to you first-hand. Record the spec's `- approved:`
   line from their words, and `spec approved by <handle>` in the ledger. A
   spec author never records approval on a relayed word.
