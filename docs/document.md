# Doc: user docs

Anything a user of the deliverable reads: a user manual, install
instructions, README guide sections. The pod specifies nothing about their
form; the space's docs standards apply when it has any.

- **Lives in:** the code repo, on `change/<id>` until merged.
- **Written by:** the writer in a full change with a user-visible
  requirement, else the builder whose change touches them. Reference docs
  (docstrings, API docs, `--help`) are code.
