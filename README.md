# swe-pod

The SWE Pod is a ***spec-first*** software engineering process run by a pod of
Claude Code ***agents***. You approve a spec. Fresh agents then build, review
and test it, and merge on your word. Every process artifact (spec, plan,
ledger, evidence) lands in a ***Project Space***, a git repo kept apart from
the code.

The process is `PROCESS.md`. A Project Space keeps no copy of it and pins no
version: every space follows the swe-pod checkout installed on the node.

The SWE Pod can sit on top of an ***Agent Mesh***, distributed agents using a
git repo as a message bus, which is useful for placing agents (test agents,
say) on specific hardware. `MESH.md` holds the rules a pod adds on a mesh.
Without one, every agent runs locally and you never need `MESH.md`.

The process is ***sized*** per change:

- **light** (the default): one builder writes the code and unit tests, one
  fresh reviewer reviews the change and runs verify. No plan; the lead's brief
  is the plan.
- **full**: several repos, an interface or data-format change, or a fault that
  would be costly or show late. A plan, builders per task, a test agent, a
  reviewer, and a writer when users see the change.
- **spike**: one builder, no review; the output is a write-up, never merged.

Requirements can be marked at risk. Blind project-level tests, written from
the spec alone, go only to at-risk requirements whose expected result is a
number or a physical behavior derivable without the code.

The SWE Pod understands ***natural language***: there is no command set to
learn; you treat the pod like a team. Project Spaces let teams of humans
direct collaborating pods.

It was written for self, is offered as is, and is fully expected to be
superseded by something better, and soon.

## Pod roles

Each role is an agent defined in `agents/swe-<role>.md`. The builder never
reviews or verifies its own work, and every role runs on Opus.

- **Human**: you. Approves the spec, which is the go, and says when to merge.
- **Lead**: your own session from the go. Creates branches, writes briefs,
  dispatches the other roles, keeps the ledger, makes rulings, and merges on
  your word. Writes no code, tests or spec.
- **Spec**: draws out your intent one question at a time and writes
  `spec.md`. It can be your own session, a subagent or a mesh agent; for the
  latter two the lead relays its questions and your answers.
- **Plan** (full only): writes `plan.md`, by the spec author or, on request, a
  fresh planner.
- **Build**: writes code, unit tests and shipped docs, test first.
- **Test**: writes blind tests from the spec when a requirement calls for
  them, and in a full change runs verify and writes the evidence.
- **Review**: reviews a task, a fix round or the whole change from its records
  and diffs, and changes nothing. In a light change it also runs verify.
- **Doc** (full only, when users see the change): brings the user manual,
  install instructions and README guide sections in line with the spec.
- **Librarian**: the Project Space's only writer. Checks each record and
  commits it.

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
standards, from your Claude guidance and the repos' instruction and linter
files, into the space's `standards.md`, offering a common default (PEP 8 for
Python) where it finds none.

## Usage

Open Claude Code in the project space and talk to the pod like a team:

1. "Start a pod for ..." (light), or "a full pod for ...". The spec author
   reads the code, plays the request back and asks the one question that
   matters most, then drafts the spec. Tell it how you want the work run
   ("run the tests on a linux-server node") and it records that as a planning
   instruction.
2. "Approved." That is the go: the lead branches each code repo
   (`change/<id>`) and dispatches the work. In the CodeAgentSwarm app each
   member opens in its own tab, which you can watch and talk to; otherwise
   members run as subagents of the lead's session.
3. "Where are we?" at any time. The `swe-pod` skill answers from the records
   and regenerates `STATUS.md`.
4. "Merge it" when satisfied.

## Pushes and permissions

Builders push only `change/<id>` branches; nothing lands on a code repo's
`main` without your word. The Project Space must be pushable. Check access
with:

```sh
./swe-pod/access.sh --space <space> --write-space --write-code \
  --repo <code clone>
```

## Budgets

These agents add up to real token costs. Size is the main lever: a light
change starts two agents. Agent- or live-class test runs are listed with
their caps and expected wall time in s, and the lead asks you before any run
not listed or past twice its estimate.
