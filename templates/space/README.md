# <project>-space

Project Space for `proj:<project>`: <one sentence on what the project builds>.
The pod's docs for each change (spec, design, plan, test plan, reviews) and
the blind tests live here; the code and user docs live in the code repos
`pod.yaml` names.

Start with `AGENTS.md`.

## Layout

```
space.yaml           memory-space manifest (kind: project, shareable profile)
pod.yaml             code repos, merge order, mesh placement
AGENTS.md            read order and standing rules
standards.md         the standards the work meets
tests/               regression suite and its test plan
changes/<id>/        one folder per change, its docs
changes/archive/     integrated changes, as <yyyy-mm-dd>-<id>/
issues/              known work no change has satisfied, one file per issue
issues/archive/      the issues a change took up or satisfied
decisions/           <YYYYMMDDTHHMMZ>-<slug>.md, one file per decision
notes/  lore/        notes and verified gotchas
```

The process is swe-pod's `PROCESS.md`; each doc's path and form is its
definition in swe-pod's `docs/`.
