#!/bin/sh
# standards-test.sh: test standards.sh on fixtures it builds in a temporary
# folder: the survey trigger (docs/standards.md, "The survey"), the section
# fingerprint and the staleness check at the go ("At the go"). Prints one
# line per case, then PASS (exit 0) or FAIL (exit 1). POSIX sh; BSD and GNU
# tools.
set -eu

here=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd)
S="$here/../standards.sh"
T=$(mktemp -d "${TMPDIR:-/tmp}/standards-test.XXXXXX")
trap 'rm -rf "$T"' EXIT
trap 'exit 1' INT TERM
fails=0

say() { printf '%s\n' "$*"; }
pass() { say "ok $1"; }
fail() { say "FAIL $1: $2"; fails=$((fails + 1)); }

# Run standards.sh, keeping its output in $out and its exit status in $rc.
run() {
  rc=0
  out=$(sh "$S" "$@" 2>&1) || rc=$?
}

# expect <case> <exit status> <exact output>
expect() {
  if [ "$rc" -ne "$2" ]; then
    fail "$1" "exit $rc, wanted $2; output: $out"
  elif [ "$out" != "$3" ]; then
    fail "$1" "output: $out; wanted: $3"
  else
    pass "$1"
  fi
}

sha12() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | cut -c1-12
  else
    shasum -a 256 | cut -c1-12
  fi
}

g() { git -c user.name=t -c user.email=t@example.invalid \
  -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"; }

commit() {
  g -C "$1" add -A >/dev/null
  g -C "$1" commit -q -m "$2" >/dev/null
  g -C "$1" rev-parse --short=7 HEAD
}

# --- R6: the survey trigger ---------------------------------------------

run surveyed "$T/none/standards.md"
expect "R6.S1 no standards.md" 1 "unsurveyed: no standards.md"

cat > "$T/template.md" <<'EOF'
# Standards: proj:demo

<!--
The standards this project's work is held to.
- surveyed: <handle> <YYYY-MM-DDTHH:MMZ>
-->

## Not found
EOF
run surveyed "$T/template.md"
expect "R6.S2 unfilled template" 1 "unsurveyed: no surveyed line"

cat > "$T/oneline.md" <<'EOF'
# Standards: proj:demo
<!-- - surveyed: agallojr 2026-12-01T18:35Z -->
EOF
run surveyed "$T/oneline.md"
expect "R6.S2 surveyed line inside a one-line comment" 1 \
  "unsurveyed: no surveyed line"

cat > "$T/fenced.md" <<'EOF'
# Standards: proj:demo

```markdown
- surveyed: agallojr 2026-12-01T18:35Z
```
EOF
run surveyed "$T/fenced.md"
expect "R6 surveyed line inside fenced code" 1 "unsurveyed: no surveyed line"

cat > "$T/badutc.md" <<'EOF'
# Standards: proj:demo

- surveyed: agallojr 2026-12-01 18:35
EOF
run surveyed "$T/badutc.md"
expect "R6 surveyed line without a UTC" 1 "unsurveyed: no surveyed line"

cat > "$T/surveyed.md" <<'EOF'
# Standards: proj:demo

<!--
- surveyed: <handle> <YYYY-MM-DDTHH:MMZ>
-->

- surveyed: agallojr 2026-12-01T18:35Z
EOF
run surveyed "$T/surveyed.md"
expect "R6.S3 surveyed file" 0 "surveyed: agallojr 2026-12-01T18:35Z"

# --- the fingerprint ------------------------------------------------------

cat > "$T/guide.md" <<'EOF'
# Guidance

## Python & code

- venv, always.
- Lines at most 88 characters.

```sh
# not a heading
```

### Imports

- Grouped at the top.

## Writing

- Be concise.
EOF
want=$(printf '%s\n' '## Python & code' '' '- venv, always.' \
  '- Lines at most 88 characters.' '' '```sh' '# not a heading' '```' '' \
  '### Imports' '' '- Grouped at the top.' '' | sha12)
run fp "$T/guide.md" "Python & code"
expect "fingerprint spans the section, its subsections and fences" 0 "$want"

want=$(printf '%s\n' '## Writing' '' '- Be concise.' | sha12)
run fp "$T/guide.md" "Writing"
expect "fingerprint of the last section runs to the end" 0 "$want"

run fp "$T/guide.md" "Shell"
expect "fingerprint of a missing section" 1 \
  "standards.sh: no section \"Shell\" in $T/guide.md"

# --- R3: staleness at the go ----------------------------------------------

# The product: a swe-pod repo with docs/standards.md, its section edited.
P=$T/swe-pod
mkdir -p "$P/docs"
cat > "$P/docs/standards.md" <<'EOF'
# Doc: the standards

## Product standards

### Python
- PEP 8.

### Shell
- POSIX sh.
EOF
g init -q -b main "$P"
p0=$(commit "$P" "first")

# A code repo with its formatter config, and a clone of it, so the head
# is read from origin.
U=$T/up
mkdir -p "$U"
printf '[tool.black]\nline-length = 100\n' > "$U/pyproject.toml"
printf 'x = 1\n' > "$U/app.py"
g init -q -b main "$U"
u0=$(commit "$U" "first")
g clone -q "$U" "$T/code" 2>/dev/null

# The operator's guidance, as a file named in entries by its name alone.
mkdir -p "$T/op"
cp "$T/guide.md" "$T/op/best-practices.user.md"
fpy=$(sh "$S" fp "$T/op/best-practices.user.md" "Python & code")
fwr=$(sh "$S" fp "$T/op/best-practices.user.md" "Writing")

Q=best-practices.user.md
cat > "$T/std.md" <<EOF
# Standards: proj:demo

- surveyed: agallojr 2026-12-01T18:35Z

### S1 Python line length
- area: code
- applies to: code
- source: code:pyproject.toml@$u0
- check: grep -q 'line-length = 100' pyproject.toml

### S2 Python
- area: code
- applies to: all
- source: verbatim, from the operator's guidance, $Q "Python & code" #$fpy
- venv, always.

### S3 Writing
- area: docs
- applies to: all
- source: verbatim, from the operator's guidance, $Q "Writing" #$fwr
- Be concise.

### S4 Shell
- area: code
- applies to: all
- source: swe-pod:docs/standards.md@$p0, section "Shell"

### S5 Tests
- area: tests
- applies to: all
- source: default, unconfirmed
pytest, https://docs.pytest.org/

### S6 Old rule
- removed: agallojr 2026-12-02T10:00Z
EOF
G="--guidance $T/op/best-practices.user.md"
R="--repo code=$T/code --repo swe-pod=$P"

run stale $R $G "$T/std.md"
expect "R3.S2 nothing moved" 0 ""

# An edit to another file of the code repo, and to another section of the
# product standards, moves nothing.
printf 'x = 2\n' > "$U/app.py"
commit "$U" "app" >/dev/null
g -C "$T/code" fetch -q origin
sed 's/PEP 8\./PEP 8, 88 characters./' "$P/docs/standards.md" > "$T/p.md"
mv "$T/p.md" "$P/docs/standards.md"
commit "$P" "python" >/dev/null
run stale $R $G "$T/std.md"
expect "R3.S2 edits outside every cited source" 0 ""

# R3.S1: the operator edits the cited section of their guidance.
printf '%s\n' '# Guidance' '' '## Python & code' '' '- venv, always!' \
  '' '## Writing' '' '- Be concise.' > "$T/op/best-practices.user.md"
run stale $R $G "$T/std.md"
expect "R3.S1 operator guidance edited" 1 "standards stale: S2 Python: \
verbatim, from the operator's guidance, best-practices.user.md \
\"Python & code\" #$fpy moved"

# A guidance section that is gone counts as moved.
printf '%s\n' '# Guidance' '' '## Writing' '' '- Be concise.' \
  > "$T/op/best-practices.user.md"
run stale $R $G "$T/std.md"
expect "R3.S1 operator guidance section removed" 1 "standards stale: S2 \
Python: verbatim, from the operator's guidance, best-practices.user.md \
\"Python & code\" #$fpy moved"
cp "$T/guide.md" "$T/op/best-practices.user.md"

# R3.S3: a source that cannot be read: no guidance file given, a repo
# with no checkout, a sha the clone does not hold.
run stale $R "$T/std.md"
expect "R3.S3 guidance file not given" 1 "standards unchecked: S2 Python: \
verbatim, from the operator's guidance, best-practices.user.md \
\"Python & code\" #$fpy unreadable
standards unchecked: S3 Writing: verbatim, from the operator's guidance, \
best-practices.user.md \"Writing\" #$fwr unreadable"

run stale --repo swe-pod=$P $G "$T/std.md"
expect "R3.S3 repo checkout not given" 1 "standards unchecked: S1 Python \
line length: code:pyproject.toml@$u0 unreadable"

sed "s/@$u0/@0123abc/" "$T/std.md" > "$T/std-badsha.md"
run stale $R $G "$T/std-badsha.md"
expect "R3.S3 sha the clone does not hold" 1 "standards unchecked: S1 \
Python line length: code:pyproject.toml@0123abc unreadable"

cat > "$T/std-old.md" <<'EOF'
- surveyed: agallojr 2026-12-01T18:35Z

### S1 Markdown docs
- source: verbatim, from the operator's guidance
EOF
run stale $R $G "$T/std-old.md"
expect "R3.S3 a source in no form of a level" 1 "standards unchecked: S1 \
Markdown docs: verbatim, from the operator's guidance unreadable"

# A section of another product's guidance is no level (R7.S2), even with
# its repo given: only swe-pod's docs/standards.md is cited by section.
M=$T/agent-mesh
mkdir -p "$M/guidance"
cp "$T/guide.md" "$M/guidance/best-practices.base.md"
g init -q -b main "$M"
m0=$(commit "$M" "first")
cat > "$T/std-mesh.md" <<EOF
- surveyed: agallojr 2026-12-01T18:35Z

### S1 Writing
- source: agent-mesh:guidance/best-practices.base.md@$m0, section "Writing"
EOF
run stale $R --repo agent-mesh=$M $G "$T/std-mesh.md"
expect "R7.S2 agent-mesh guidance is not a level" 1 "standards unchecked: \
S1 Writing: agent-mesh:guidance/best-practices.base.md@$m0, section \
\"Writing\" unreadable"

# R3.S4: the repo's config file changes on the default branch, seen
# through origin although the clone's own main has not moved.
printf '[tool.black]\nline-length = 120\n' > "$U/pyproject.toml"
commit "$U" "config" >/dev/null
g -C "$T/code" fetch -q origin
run stale $R $G "$T/std.md"
expect "R3.S4 repo config changed on the default branch" 1 "standards \
stale: S1 Python line length: code:pyproject.toml@$u0 moved"

# A default branch other than main.
g -C "$U" branch -q -m main develop
g -C "$T/code" fetch -q origin
run stale $R --branch code=develop $G "$T/std.md"
expect "R3.S4 repo config on a named default branch" 1 "standards stale: \
S1 Python line length: code:pyproject.toml@$u0 moved"

# The product standards section edited on swe-pod's default branch.
sed 's/POSIX sh\./POSIX sh, BSD and GNU./' "$P/docs/standards.md" \
  > "$T/p.md"
mv "$T/p.md" "$P/docs/standards.md"
commit "$P" "shell" >/dev/null
run stale --repo code=$T/code --branch code=develop --repo swe-pod=$P $G \
  "$T/std.md"
expect "R3 product standards section edited" 1 "standards stale: S1 Python \
line length: code:pyproject.toml@$u0 moved
standards stale: S4 Shell: swe-pod:docs/standards.md@$p0, section \
\"Shell\" moved"

run stale "$T/none.md"
expect "no standards file is a usage error" 2 \
  "standards.sh: no file $T/none.md"

if [ "$fails" -ne 0 ]; then say "FAIL $fails case(s)"; exit 1; fi
say PASS
