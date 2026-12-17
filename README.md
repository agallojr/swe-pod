# swe-pod

The SWE Pod is a ***spec-first*** software engineering process run by a pod of
Claude Code ***agents***. You approve a spec. Fresh agents then plan, build, review
and test it, and merge on your word. Every process artifact (spec, plan, etc.) lands in a ***Project Space***, a git repo kept apart from the code.

The SWE Pod can sit on top of an ***Agent Mesh*** - distributed agents using a git repo as a message bus. This is useful for deploying agents (e.g. test agents) to specific hardware resources. You do not need the agent mesh to run SWE Pod but then all agents  run locally, still using the Project Space for note keeping.

The SWE Pod process is ***tunable*** - spike, trivial, small, medium, large - this sets the heft of the process. Small projects get terse specs and less exhaustive test plans, while large projects get the works. Spikes wing it. Within a spec, individual requirements can also be tagged with a risk level, which also aids in auto-tuning the process. The human user can inject themselves into the process at normal milestones (e.g. spec review), or not.

The SWE Pod is written in and understands ***natural language*** - there is no command set to learn - you treat the Pod like a team. Project Spaces make it possible for teams of humans to direct collaborating SWE Pods.

SWE Pod is similar to but not quite the same as other process-oriented approaches to agent-assisted software engineering. It was written for self, offered it as-is, and fully expect it to be superseded by something else and better, and soon.


## Pod Agent Roles

Each role can be assigned to an agent (whose role responsibilities are defined in `agents/swe-<role>.md`). While a small project might shrink the pod by assigning spec writing and project planning to the same agent, the spec author, builder, and tester are never the same agent. Not all roles need coverage in small efforts. 

Where each role runs is the project's placement, a line in the Project Space's `pod.yaml`: `local`, or an environment class of the mesh such as `linux-server`. Pod roles are not node roles: no mesh node lists one in its setup. A mesh task names its role (`pod_role:`), and any node of the class the placement names runs it as that role.

- **Human** - you. Approves the spec, says go, and says when to merge.
- **Lead** - your own session after you ask the pod to go. Creates
  branches, writes briefs, dispatches the other roles, keeps the ledger, makes
  rulings, and merges on your word. Writes no code, tests or spec.
- **Spec** - this agent draws out your intent one question at a time and writes
  `spec.md`. Writes no code or tests. It can be your own session, a sub-agent, or an agent on the mesh - for the latter two, the Lead relays its questions to you and your answers back, and records your approval. A useful practice is to have a normal chat with Claude, storing thoughts in the Project Space, then when ready, invoke the SWE Pod to codify the context as spec. 
- **Plan** - turns the approved spec into `plan.md` stored in the Project Space: tasks, waves and a risk table. For a large change it is a fresh agent that never saw the spec
  conversation. Large projects can have parallelized plans with sets of builders and testers. 
- **Build** - writes code, unit tests and shipped docs; in a change with a doc task, only the reference docs that sit with the code (API docs, docstrings and `--help` text). May suggest open-box tests up the chain for the project Lead to assign for Test. 
- **Test** - writes project-level closed-box tests blind from the spec, without seeing
  the build, then runs verify and writes the evidence.
- **Review** - overarching oversight - reviews a task, fix round or whole change from its records and diffs, and changes nothing.
- **Doc** - the tech writer (`agents/swe-doc.md`). In a medium or large change that alters what a user sees, brings the user manual, installation instructions and the guide parts of the README in line with the spec, tersely. Writes no code, tests or spec.
- **Librarian** - the the Project Space's only writer. Checks each record and commits it, prevents document churn. 


## Installation

Clone swe-pod and run its installer:

```sh
git clone https://github.com/agallojr/swe-pod
./swe-pod/install.sh
```

The installer symlinks the seven agent role definitions (spec, plan, lead, build,
test, review, doc) and the `swe-pod` skill into
your global Claude config - `~/.claude/`, or `$CLAUDE_CONFIG_DIR` - so every
session sees the same agents and skills, and a `git pull` of swe-pod reaches
Claude via these symlinks. 

It also provides `space-librarian`, the Project Space's writer, which
checks each record before it commits it. That skill comes from the
***agent-mesh*** repo, and the installer asks whether this machine will run a mesh
node:

- **No** (`--no-mesh`, the default) fetches just that skill - a sparse clone
  of agent-mesh into `swe-pod/.deps/`, about 270 KB. No mesh needed.
- **Yes** (`--mesh`) clones all of agent-mesh beside swe-pod, or at
  `--agent-mesh <path>`, ready for you to set up a node from its `INSTALL.md`.
  Then rerun the installer.
- On a machine that already is a mesh node, it asks nothing and uses the
  bus's copies (below).

Rerun the install script it to update. `--check` verifies the install and `--uninstall` removes it. On an agent mesh node, run the same installer on every node: any node of a class the placement names may be asked to run any pod role.

Every role definition pins Claude Opus; the lead is your own session, so suggest starting it on Opus too. The idea here is to size the SWE process by the number and depth of tests, the richness of the spec, the oversight of independent auditors or not, rather than hiring less qualified agents. 


## Project Init

A Project Space is a plain git repo with one branch, `main`. Ask for one in
a Claude Code session, naming the project and the local clones of its code
repos:

> "Set up a project space for my-project, with the code in ~/src/my-project and
> ~/src/my-proj-lib."

The `swe-pod` skill works out the rest - it creates a private
GitHub repo `<you>/my-project-space`, initializes it, and makes the first
commit.

The Lead then looks for your coding and test standards - in your own Claude guidance and in the code repos' instruction and linter files - and records them in the space's `standards.md`, verbatim or by reference. If it finds none for a language it says so and offers the common default (e.g. PEP 8 for Python) for you to confirm. Every brief quotes the standards that apply, and reviewers check against them.


## Usage

Open Claude Code, point it at the project space, and talk to the pod like a
team. E.g.: 

1. First, you might be having a normal chat with Claude, refining ideas, doing scratch work - these would be captured in the project space. Note when using the mesh, agents by default use a "tmp" space for this kind of pre-work unless pointed at a specific project space - some "tmp" spaces might just die, and some might get promoted - at some point you might be ready to spawn a pod and initiate a project from a chat. 

2. "Start a {small, medium, large} pod for this effort", or let the Lead agent choose. The Spec agent, running in your session or if told to the Lead will spawn it in a subagent, asks questions (if needed) and drafts the spec. You can tell it how you want the work to be planned - e.g. "run the tests on a linux-server node of the mesh" - and it records that in the spec as planning instructions, which the plan and the Lead then follow. You might make other process customizations which will be recorded and followed.

3. "Approved." Read the plan, give the go. The Lead branches each code repo (`change/<id>`) and dispatches the work. Run from the CodeAgentSwarm app, the Lead opens each pod member in its own tab, in a project coloured for that change, which you can watch and talk to, and closes the tab once the member's record is filed; it learns a member is done from the record the member writes, so telling the Lead "T3 is done" moves it on at once. Without the app, members run as subagents of the Lead's session.

4. "Where are we?" - ask at any time. The `swe-pod` skill answers from the records,
   and can regenerate `STATUS.md`. The plan is modifiable mid-flight.

5. "Merge it" - when satisfied, give the order to commit and push.


## Standards

The SWE Pod comes with its own standards for specs, plans, and tests. Code is written to spec with a test-first approach.

Coding standards, and the use of specific testing or other quality assurance tools is not specified by the SWE Pod. As Project Spaces can be shared, one might expect coding standards to be carried with it. A user or an organization might have their own standards. At time of Project Space init, the Pod Lead will attempt to locate these in context and use them. If none found, some default *might* be used (e.g. PEP8 for Python) but none is guaranteed unless made explicit. 


## Pushes & Permissions

The Pod builders will use a branch of the project's repo(s) and the delivery happens above them in the process. The Project Space will want to be pushable. The Lead will attempt to secure these permissions, or notify the user if it cannot, perhaps because it would violate the user's own strict permissions.

You can manually check these permissions:

```sh
./swe-pod/access.sh --space <space> --write-space --write-code --repo <code clone>
```


## Budgets

All these agents can add up to real token costs (perhaps consider the cost of a human pod in comparison). Consider also how software engineering process spans human and non-human actors.

Sizing the project {small, medium, large} impacts costs directly. Medium and large project planning includes test case runtime estimates, which you can ask to review before giving the go-ahead.







