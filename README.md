# swe-pod

The SWE Pod is a spec-first software engineering process run by a pod of
Claude Code agents. You approve a spec. Fresh agents then plan, build, review
and test it, and you merge on your word. Every record lands in a Project
Space, a git repo kept apart from the code.

It is Markdown only. There is a process (`PROCESS.md`), six role definitions
(`agents/`), one skill (`skills/swe-pod/`) and templates. Nothing is compiled.

Version: `swe-pod-process@4`. Design doc: `SPEC.md`.

## Do you need Agent Mesh?

You need its code for one skill. You do not need a running mesh.

| | Single seat | On a mesh |
|---|---|---|
| From agent-mesh | the `space-librarian` skill | a full node install |
| Bus, nodes, poller | none | yes |
| Who runs the tasks | your session and its local subagents | local, or remote nodes for test and review |
| Project Space | a plain git repo with one branch, `main`, on any remote | the same repo, mounted under `<bus>/spaces/` |
| Who commits records | your session, through `space-librarian` | the space's mesh librarian, through the same skill |

`space-librarian` is the space's only writer. Before it commits a record, it
checks three things. The record holds no real hostnames, home paths or
credential names. Every citation in it resolves. Its id is new. Then it
commits that record alone and pushes it to `main`. With no bus, it takes the
values it checks for from the local machine. The skill lives in agent-mesh
because the mesh's core and lore spaces use it too, so there is one copy.
You need agent-mesh `main` at or after `3cf692a`, which added the
integrate mode.

## Install (once per user)

Link, don't copy, so a `git pull` reaches every session. Install only into
your global Claude config (`~/.claude/`, or `$CLAUDE_CONFIG_DIR` if you set
it). Never install into a project's `.claude/`, a code repo or a Project
Space.

```sh
git clone https://github.com/agallojr/swe-pod <swe-pod>
git clone https://github.com/agallojr/agent-mesh <agent-mesh>
mkdir -p ~/.claude/agents ~/.claude/skills
ln -sf  <swe-pod>/agents/swe-*.md               ~/.claude/agents/
ln -sfn <swe-pod>/skills/swe-pod                ~/.claude/skills/swe-pod
ln -sfn <agent-mesh>/skills/space-librarian     ~/.claude/skills/space-librarian
```

`<swe-pod>` and `<agent-mesh>` are absolute paths. To check, run the command
below. A new session's `/agents` should then list six `swe-*` agents.

```sh
ls -l ~/.claude/agents/swe-*.md ~/.claude/skills/{swe-pod,space-librarian}
```

Every role definition pins `model: opus`. The lead is your own session, which
no file pins, so start it on Opus.

**On a mesh node**, the agent-mesh installer already links `space-librarian`.
Mount this repo in the bus at `<bus>/swe-pod/` (the path matters, because mesh
tasks name `swe-pod/agents/swe-<role>.md`), then link from there:

```sh
git -C <bus> submodule add -b main https://github.com/agallojr/swe-pod swe-pod
git -C <bus> config -f .gitmodules submodule.swe-pod.ignore all
```

## Start a Project Space (once per project)

First create an empty remote repo for the space. Any git remote works,
including a local bare repo. `<space>` is the absolute path of the new
checkout.

```sh
git init -b main <space>
cp -R <swe-pod>/templates/space/. <space>/
cp <swe-pod>/PROCESS.md <space>/
```

Fill in every `<placeholder>`:

- `space.yaml`: `id: proj:<name>`, `title`, `owners`, `visibility`.
- `pod.yaml`: one line per code repo with its `remote` and `pin` (the commit
  the project stands on), the merge order in `depends`, and the large-change
  `gates`.
- `README.md` and `AGENTS.md`: the project's name, and one sentence on what it
  builds.

Make the first commit yourself. After that, every commit goes through the
librarian.

```sh
git -C <space> add -A
git -C <space> commit -m "Start the Project Space"
git -C <space> remote add origin <space repo url>
git -C <space> push -u origin main
```

Keep a local clone of each code repo, with `origin` at its `pod.yaml` remote,
and tell the lead where it is. Leave `STATUS.md` out. The `swe-pod` skill
generates it. Record templates stay in `<swe-pod>/templates/records/`, where
agents read them.

**On a mesh**, also mount the space under `<bus>/spaces/` and list it in
`<bus>/spaces.yaml` with `access: rw` and its librarian's role. The agent-mesh
operator manual covers mounting a memory space. Sessions then load it with
"load <project>".

## Use

Open Claude Code in `<space>`, on Opus, and talk in plain words. There are no
commands. The pod runs only when you ask for one. Anything else is ordinary
conversation.

1. "Start a pod: <what you want>", or "a small pod for ...". The spec author
   asks one question at a time and drafts the spec.
2. "Approved." For a trivial, small or medium change, that is the go. For a
   large one, skim the plan first, then say "go". The lead creates
   `change/<id>` in each code repo and dispatches the tasks.
3. "Where are we?" at any time. The `swe-pod` skill answers from the records
   and can regenerate `STATUS.md`.
4. "Merge it" once verify is green. The lead merges in dependency order and
   advances the pins.

A change runs five stages: spec, plan, build, verify and integrate. Its size
sets how much process it gets. Small is the default. Only you set the size.

| Size | Plan | Review | Tests | Fix rounds |
|---|---|---|---|---|
| trivial | stub | none | verify only | 2 |
| small | terse, with a risk table | whole change, Critical and Important only | blind tests where at risk, then verify | 2 |
| medium | short | per wave if more than one, plus whole change | separate test-writing and verify | 3 |
| large | full, by a fresh planner | per wave, per at-risk task, plus whole change | separate test-writing and verify | 3 |

`PROCESS.md` is the authority. Agents follow it, quoted into their briefs.

## Rules for your guidance overlay

The pod commits to code repos and to the space, and it writes specs and tests.
If your base rules forbid that without your say-so, add these three rules to
your deployment's guidance overlay. Until G1 is in place, you make the commits
yourself, and the lead gives you the commands.

- **G1. Pod commit scope.** In a pod's code repos, the lead creates each
  `change/<id>` branch at the go, and builders commit to it and push it. No
  other branch is created or pushed. The space's librarian may commit to the
  space's `main` and push it. Never commit to or push a code repo's `main`,
  and never force-push. Merging, and deleting a merged branch, happen only on
  the human's word.
- **G2. A pod change counts as asking.** This applies to the base rules "no
  separate spec files unless asked" and "write test modules only when asked".
- **G3. A listed test run after the go counts as operator-posted.** Under
  any budget policy for long runs, a test or verify task the lead posts after
  the go counts as operator-posted, for every run the plan lists. The
  policy's caps and ask points still hold.

These rules loosen nothing else. If you run agent-mesh's git gate, add the
space root and each code checkout to `~/.claude/mesh-git-allowlist.txt`. A
check expected to take over 60 s runs under your long-run fences like any
other run.

## On a mesh

- Roles: `swe.spec`, `swe.plan`, `swe.lead`, `swe.build`, `swe.test` and
  `swe.review`. A node adds the ones it takes to `AGENT_ROLES` in its identity
  file.
- Dispatch: the lead posts a `task.request` to `role:swe.<role>` with
  `project: proj:<name>`, and optionally `needs:` for an environment class.
  Remote agents return their files in the task result, and the lead files
  them through the librarian.
- Build stays local for now, because a mesh executor does not touch git.
- The ledger names the role, local or mesh, and the environment class, never
  a machine. That keeps the space shareable with people who have no mesh. A
  project can switch between single seat and mesh at any stage boundary.

## Layout

```
PROCESS.md            the process, as agent instructions (the authority)
SPEC.md               design doc
agents/swe-*.md       role definitions: spec, plan, lead, build, test, review
skills/swe-pod/       status, go and traceability skill; STATUS.md format
templates/space/      a new Project Space (copied once per project)
templates/records/    record formats (read in place, never copied)
spec-process.*        process diagram (D2 source, SVG, PNG)
```

## Development

The pod is developed as a pod itself: project `proj:swe-pod`, with Project
Space `agallojr/swe-pod-space`.
