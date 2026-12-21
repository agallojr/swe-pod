# swe-pod

The SWE Pod is a ***spec-first*** software engineering process run by a pod of
Claude Code ***agents***. You approve a spec. Fresh agents then build, review
and test it, and merge on your word. The pod's docs for each change land in
a ***Project Space***, a git repo kept apart from the code.

The pod is defined in three places: the process, `PROCESS.md`; the roles,
`agents/swe-<role>.md`; and the docs, `docs/`, one definition each:

| Doc | What it is |
|---|---|
| spec | why, and an enumeration of requirements with scenarios |
| design | approaches, the one picked, the interface tests drive; optional in a light change |
| plan | the tasks, and the progress of every one |
| test plan | one row per scenario of the spec: what checks it, at what cost |
| code | the deliverable |
| standards | what the work is held to, which source wins, when it went stale; swe-pod's product standards |
| tests | unit tests and blind tests; code |
| review | a reviewer's findings, and verify's results |
| user docs | anything a user reads; unspecified |

A Project Space keeps no copy of any of them and pins no version: every
space follows the swe-pod checkout installed on the node.

The SWE Pod can sit on top of an ***Agent Mesh***, distributed agents using a
git repo as a message bus, which is useful for placing agents (the reviewer
that runs verify, say) on specific hardware. `MESH.md` holds the rules a
pod adds on a mesh. Without one, every agent runs locally and you never
need `MESH.md`.

The process is ***sized*** per change:

- **light** (the default): one builder writes the code and unit tests, one
  fresh reviewer reviews the change and runs verify. The lead writes a short
  plan and test plan at the go.
- **full**: several repos, an interface or data-format change, or a fault that
  would be costly or show late. A design, builders per task, a test agent for
  blind tests, reviewers (the whole-change one runs verify), and a writer
  when users see the change.
- **spike**: one builder, no review; the output is a write-up, never merged.

Requirements can be marked at risk. Blind project-level tests, written from
the spec alone, go only to at-risk requirements whose expected result is
derivable without the code: a number, a physical behavior, or what a script
or program does on fixed inputs (exit status, output, files written).

The SWE Pod understands ***natural language***: there is no command set to
learn; you treat the pod like a team. Project Spaces let teams of humans
direct collaborating pods.

It was written for self, is offered as is, and is fully expected to be
superseded by something better, and soon.

## Pod roles

Each role is an agent defined in `agents/swe-<role>.md`, and named
`swe.<role>` in tasks and tab titles. The builder never reviews or verifies
its own work, and every role runs on Opus.

- **Human**: you. Approves the spec, which is the go, and says when to merge.
- **Lead** (`swe.lead`): your own session from the go, which reads
  `agents/swe-lead.md` and acts as it; the pod never starts a lead
  subagent. Creates branches, keeps the plan, dispatches the other roles,
  makes rulings, and merges on your word. Writes no code, tests or spec.
  It runs on a node that may file into the space: on a mesh, any node
  when the space is open (`librarian: none` in `spaces.yaml`), or only the
  node holding its gatekeeping role when it names one. Elsewhere, place
  roles on a node instead.
- **Spec author** (`swe.spec`): draws out your intent one question at a time and writes
  the spec and design. It can be your own session, a subagent or a mesh agent; for the
  latter two the lead relays its questions and your answers.
- **Planner** (`swe.plan`, full only): writes the plan's tasks and the test plan, by the
  spec author or, on request, a fresh planner.
- **Builder** (`swe.build`): writes code, unit tests and shipped docs, test first.
- **Test agent** (`swe.test`): only writes blind tests from the spec, when a requirement
  calls for them, and stays blind.
- **Reviewer** (`swe.review`): reviews a task, a fix round or the whole change from its
  docs and diffs, and changes nothing. The whole-change review, in every size, audits
  the change's docs and runs verify, its results in the review.
- **Writer** (`swe.doc`, full only, when users see the change): brings the user manual,
  install instructions and README guide sections in line with the spec.
- **Librarian**: agent-mesh's `space-librarian` skill, which every space
  write goes through. It checks each doc and commits it, run by the lead's
  session. On a mesh that gatekeeps the space, only the node holding its
  librarian role runs it, and the lead runs there too.

On a mesh, `pod.yaml`'s `placement:` says where each role runs: `local`, or an
environment class such as `linux-server` (`MESH.md`).

## Installation

```sh
git clone https://github.com/agallojr/swe-pod
./swe-pod/install.sh
```

The installer symlinks the role definitions and the `swe-pod` skill into your
global Claude config (`~/.claude/`, or `$CLAUDE_CONFIG_DIR`), so a `git pull`
of swe-pod reaches every session. It also provides `space-librarian`, the
Project Space's writer, from the ***agent-mesh*** repo, and asks whether this
machine will run a mesh node:

- **No** (`--no-mesh`, the default) fetches just that skill, a sparse clone of
  agent-mesh into `swe-pod/.deps/`, about 270 KB.
- **Yes** (`--mesh`) clones all of agent-mesh beside swe-pod, or at
  `--agent-mesh <path>`, for you to set up a node from its `INSTALL.md`. Then
  rerun the installer.
- On a machine that already is a mesh node, it asks nothing and uses the
  bus's copies.

Rerun it to update. `--check` verifies the install and `--uninstall` removes
it. On a mesh, run it on every node.

## Project init

Ask for a Project Space in a Claude Code session, naming the project and the
local clones of its code repos:

> "Set up a project space for my-project, with the code in ~/src/my-project
> and ~/src/my-proj-lib."

The `swe-pod` skill shows the plan (`new-space.sh --dry-run`) and, on your
yes, creates a private GitHub repo `<you>/my-project-space`, seeds it and
records the pod's access. The lead then surveys your coding and test
standards into the space's `standards.md`, as `docs/standards.md` defines
them: from the repos' instruction and linter files, your Claude guidance and
swe-pod's own product standards, in that order of precedence, offering a
common default (PEP 8 for Python) where none speaks. At each go the lead
reports any entry whose source moved since, and waits for your word to
refresh it or go on. A standard is added or changed only on your word.

## Usage

Open Claude Code in the project space and talk to the pod like a team:

1. "Start a pod for ..." (light), or "a full pod for ...". The spec author
   reads the code, plays the request back and asks the one question that
   matters most, then drafts the spec. Tell it how you want the work run
   ("run the tests on a linux-server node") and it records that as a planning
   instruction.
2. "Approved." That is the go: the lead branches each code repo
   (`change/<id>`) and dispatches the work. Members run as subagents of the
   lead's session; only where your Claude guidance asks for tabs, in the
   CodeAgentSwarm app, each opens in its own tab, which you can watch and
   talk to.
3. "Where are we?" at any time. The `swe-pod` skill answers from each
   change's plan.
4. "Merge it" when satisfied.

## Pushes and permissions

Builders push only `change/<id>` branches; nothing lands on a code repo's
`main` without your word. Each task works in its own worktree in the pods
folder, `~/pods` unless `new-space.sh --pods <path>` names another. The
Project Space must be pushable. Check access with:

```sh
./swe-pod/access.sh --space <space> --write-space --write-code \
  --repo <code clone> --pods <pods folder>
```

## Budgets

These agents add up to real token costs. Size is the main lever: a light
change starts two agents. Every check over 60 s, and every agent- or
live-class test run, is listed with its caps and expected wall time in s,
and the lead asks you before any run not listed or past twice its estimate.
A mesh task runs at most 120 min unless the spec sets a longer timeout.
