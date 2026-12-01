#!/bin/sh
# install.sh: install the SWE Pod for this user.
#
# Links the role definitions and the swe-pod skill into the global Claude
# config, and links agent-mesh's space-librarian skill, the Project Space's
# only writer. On a mesh node it uses the bus's copy of the librarian, and
# links the pod from the bus's swe-pod (<bus>/swe-pod, where mesh tasks read
# role definitions), mounting, fetching or updating it as needed.
# Otherwise it asks: no mesh fetches only that skill (a sparse clone into
# .deps/), a mesh clones all of agent-mesh. Rerun to update.
# POSIX sh; runs with BSD and GNU tools.
set -eu

URL=${AGENT_MESH_URL:-https://github.com/agallojr/agent-mesh}
REF=${AGENT_MESH_REF:-main}
POD_URL=${SWE_POD_URL:-https://github.com/agallojr/swe-pod}
POD=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd)
CFG=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
DEPS=$POD/.deps/agent-mesh
LIB_REL=skills/space-librarian
TMP=
bus=
mode=
am=
action=install

usage() {
  cat <<'EOF'
Usage: install.sh [--mesh | --no-mesh] [--agent-mesh <path>]
       install.sh --check | --uninstall

  --no-mesh            fetch only agent-mesh's space-librarian skill
  --mesh               clone all of agent-mesh, beside swe-pod
  --agent-mesh <path>  use this agent-mesh checkout, or clone it there
  --check              verify the install and change nothing
  --uninstall          remove what this script installed

With neither --mesh nor --no-mesh it asks. On a mesh node it asks nothing:
it uses the bus's space-librarian and links the pod from <bus>/swe-pod,
mounting swe-pod in the bus (one commit, pushed) if the bus lacks it,
fetching it if this node has not, and fast-forwarding it when clean.
Installs into $CLAUDE_CONFIG_DIR, else ~/.claude. AGENT_MESH_URL and
AGENT_MESH_REF (a branch or tag) override the source of agent-mesh;
SWE_POD_URL the swe-pod URL a new bus mount records.
EOF
}

say() { printf '%s\n' "$*"; }
die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }
cleanup() { if [ -n "$TMP" ]; then rm -rf "$TMP"; fi; }
# Run a command silently; show its output only if it fails.
quiet() { o=$("$@" 2>&1) || { printf '%s\n' "$o" >&2; return 1; }; }
trap cleanup EXIT
trap 'exit 1' INT TERM

while [ $# -gt 0 ]; do
  case $1 in
    --mesh) mode=mesh ;;
    --no-mesh) mode=lib ;;
    --agent-mesh) [ $# -ge 2 ] || die "--agent-mesh needs a path"
      am=$2; shift ;;
    --agent-mesh=*) am=${1#*=} ;;
    --check) action=check ;;
    --uninstall) action=uninstall ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done
case $am in ''|/*) ;; *) am=$PWD/$am ;; esac

# The bus of this mesh node: swe-pod's superproject, else the node's
# REPO_PATH. Prints nothing when this is not a mesh node.
find_bus() {
  b=$(git -C "$POD" rev-parse --show-superproject-working-tree 2>/dev/null) ||
    b=
  if [ -n "$b" ] && [ -f "$b/product/$LIB_REL/check.sh" ]; then
    say "$b"; return 0
  fi
  f=$HOME/.agent-identity.env
  [ -f "$f" ] || return 0
  b=$(sed -n -E 's/^REPO_PATH=["]?([^"#[:space:]]+).*/\1/p' "$f" | head -n 1)
  if [ -n "$b" ] && [ -f "$b/product/$LIB_REL/check.sh" ]; then say "$b"; fi
  return 0
}

ask() {
  if [ -t 0 ]; then
    say "Will this machine run an Agent Mesh node?"
    say "  y: clone all of agent-mesh"
    printf '  n: fetch only its space-librarian skill [y/N] '
    read -r a || a=
    case $a in [yY]*) mode=mesh ;; *) mode=lib ;; esac
  else
    say "no terminal to ask; assuming --no-mesh"
    mode=lib
  fi
}

# Clone all of agent-mesh at $1, unless a checkout is already there. Never
# inside another repo's work tree, where it would ride along as an
# embedded repo.
clone_full() {
  if [ ! -e "$1" ]; then
    p=$(dirname -- "$1")
    [ -d "$p" ] || die "no folder $p"
    if git -C "$p" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
      die "$p is inside a git repo; pass --agent-mesh <path> outside any repo"
    fi
    say "cloning agent-mesh into $1"
    quiet git clone "$URL" "$1"
  fi
  [ -f "$1/$LIB_REL/check.sh" ] || die "$1 is not an agent-mesh checkout"
}

# Fetch only the librarian: a shallow, sparse clone kept in .deps/.
fetch_lib() {
  if [ -d "$DEPS/.git" ]; then
    say "updating $LIB_REL from agent-mesh $REF"
    quiet git -C "$DEPS" fetch --depth 1 origin "$REF"
    quiet git -C "$DEPS" checkout --detach FETCH_HEAD
  else
    say "fetching $LIB_REL from agent-mesh $REF"
    mkdir -p "$POD/.deps"
    quiet git clone --depth 1 --filter=blob:none --sparse --branch "$REF" \
      "$URL" "$DEPS"
    quiet git -C "$DEPS" sparse-checkout set "$LIB_REL"
  fi
}

# Push the bus's last commit, rebasing once if another node pushed first.
push_bus() {
  quiet git -C "$bus" push -q && return 0
  quiet git -C "$bus" pull -q --rebase --autostash &&
    quiet git -C "$bus" push -q
}

# On a mesh node, make <bus>/swe-pod a current checkout of main. If the bus
# does not mount swe-pod yet, mount it in a commit of its own and push it,
# so other nodes get it and no unrelated commit sweeps up a staged mount. If
# this node has not fetched it, fetch it. Otherwise fast-forward a clean
# main. A checkout with local work, or on another branch, is left as it is.
mount_pod() {
  mp=$bus/swe-pod
  if ! git -C "$bus" config -f .gitmodules submodule.swe-pod.path \
    >/dev/null 2>&1; then
    [ ! -e "$mp" ] ||
      die "$mp exists but the bus does not mount it; move it aside"
    say "mounting swe-pod in the bus at $mp"
    quiet git -C "$bus" submodule add -q -b main "$POD_URL" swe-pod
    quiet git -C "$bus" config -f .gitmodules submodule.swe-pod.ignore all
    quiet git -C "$bus" commit -q -m "Mount swe-pod in the bus" \
      -- .gitmodules swe-pod
    if push_bus; then
      say "pushed the mount; other nodes get it when they run this installer"
    else
      say "committed the mount but could not push it; other nodes need it:"
      say "  git -C $bus pull --rebase && git -C $bus push"
    fi
  elif [ ! -e "$mp/.git" ]; then
    say "fetching swe-pod into $mp"
    quiet git -C "$bus" submodule update -q --init --remote -- swe-pod
    quiet git -C "$mp" checkout -q -B main origin/main
  elif [ -n "$(git -C "$mp" status --porcelain --untracked-files=no)" ]; then
    say "left $mp as is: it has local changes"
  elif ! quiet git -C "$mp" fetch -q origin main; then
    say "left $mp as is: could not fetch swe-pod"
  else
    was=$(git -C "$mp" rev-parse --short HEAD)
    br=$(git -C "$mp" symbolic-ref -q --short HEAD) || br=
    if [ "$br" = main ]; then
      quiet git -C "$mp" merge -q --ff-only FETCH_HEAD ||
        say "left $mp as is: its main has diverged from origin"
    elif [ -z "$br" ] &&
      git -C "$mp" merge-base --is-ancestor HEAD FETCH_HEAD; then
      quiet git -C "$mp" checkout -q -B main FETCH_HEAD
      quiet git -C "$mp" branch -q -u origin/main main
    else
      say "left $mp as is: it is on ${br:-a commit not on main}, not main"
    fi
    now=$(git -C "$mp" rev-parse --short HEAD)
    if [ "$now" != "$was" ]; then say "updated $mp from $was to $now"; fi
  fi
  mp=$(CDPATH= cd -P -- "$mp" && pwd)
  if [ "$POD" != "$mp" ]; then
    say "linking from $mp, where mesh tasks read role definitions;" \
      "$POD is not used"
    POD=$mp
  fi
}

# Set LIB, the librarian to link, and FROM, where it came from.
resolve_lib() {
  if [ -n "$am" ]; then
    clone_full "$am"
    LIB=$am/$LIB_REL; FROM="agent-mesh checkout $am"; return 0
  fi
  if [ -n "$bus" ]; then
    LIB=$bus/product/$LIB_REL; FROM="this mesh node's bus, $bus"; return 0
  fi
  [ -n "$mode" ] || ask
  if [ "$mode" = mesh ]; then
    am=$(dirname -- "$POD")/agent-mesh
    clone_full "$am"
    LIB=$am/$LIB_REL; FROM="agent-mesh checkout $am"
  else
    fetch_lib
    LIB=$DEPS/$LIB_REL; FROM="agent-mesh $REF, $LIB_REL only"
  fi
}

# Link $1 at $2, replacing a link but never a real file or folder.
link() {
  if [ -e "$2" ] && [ ! -L "$2" ]; then
    die "$2 exists and is not a link; move it aside"
  fi
  ln -sfn "$1" "$2"
}

# Run the librarian's checks on a throwaway space: a clean record must
# pass and one holding a home path must be refused.
smoke() {
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/swe-pod-check.XXXXXX")
  s=$TMP/space
  mkdir -p "$s/notes"
  git init -q "$s"
  cat > "$s/space.yaml" <<'EOF'
space: 1
id: proj:install-check
kind: project
writer_model: multi-actor
header_profile: shareable
may_reference: []
EOF
  c=notes/note-20260101T0000Z-0a0a-clean.md
  k=notes/note-20260101T0000Z-0b0b-leaky.md
  printf -- '---\nid: note-20260101T0000Z-0a0a\ntitle: clean\n---\nok\n' \
    > "$s/$c"
  printf -- '---\nid: note-20260101T0000Z-0b0b\ntitle: leaky\n---\n%s\n' \
    "see /home/someone/work" > "$s/$k"
  out=$(SPACE=$s sh "$1/check.sh" "$c" "$k" 2>&1) || :
  case $out in
    *"CHECKED $c"*"REFUSED $k: profile"*) return 0 ;;
  esac
  say "space-librarian smoke test failed:"
  say "$out"
  return 1
}

do_check() {
  bad=0
  n=0
  for f in "$POD"/agents/swe-*.md; do
    l=$CFG/agents/${f##*/}
    if [ "$(readlink "$l" 2>/dev/null)" = "$f" ]; then n=$((n + 1))
    else say "missing: $l -> $f"; bad=1; fi
  done
  if [ "$(readlink "$CFG/skills/swe-pod" 2>/dev/null)" != \
    "$POD/skills/swe-pod" ]; then
    say "missing: $CFG/skills/swe-pod -> $POD/skills/swe-pod"; bad=1
  fi
  lib=$CFG/skills/space-librarian
  if [ ! -f "$lib/SKILL.md" ] || [ ! -f "$lib/check.sh" ]; then
    say "missing: $lib"; bad=1
  elif ! grep -q -- '--move' "$lib/check.sh"; then
    say "too old: $lib has no integrate mode; update agent-mesh"; bad=1
  elif ! smoke "$lib"; then
    bad=1
  fi
  [ "$bad" -eq 0 ] || die "check failed"
  say "check: ok ($n role definitions, swe-pod, space-librarian)"
}

do_install() {
  if [ -n "$bus" ]; then mount_pod; fi
  for f in "$POD"/agents/swe-*.md; do
    l=$CFG/agents/${f##*/}
    if [ -e "$l" ] && [ ! -L "$l" ]; then
      die "$l exists and is not a link; move it aside"
    fi
  done
  for l in "$CFG/skills/swe-pod" "$CFG/skills/space-librarian"; do
    if [ -e "$l" ] && [ ! -L "$l" ]; then
      die "$l exists and is not a link; move it aside"
    fi
  done
  resolve_lib
  mkdir -p "$CFG/agents" "$CFG/skills"
  n=0
  for f in "$POD"/agents/swe-*.md; do
    link "$f" "$CFG/agents/${f##*/}"; n=$((n + 1))
  done
  # Drop links to role definitions this checkout no longer has.
  for l in "$CFG"/agents/swe-*.md; do
    [ -L "$l" ] || continue
    t=$(readlink "$l")
    case $t in "$POD"/agents/*) [ -e "$t" ] || rm -f "$l" ;; esac
  done
  link "$POD/skills/swe-pod" "$CFG/skills/swe-pod"
  link "$LIB" "$CFG/skills/space-librarian"
  say "linked $n role definitions and the swe-pod skill into $CFG"
  say "space-librarian: $FROM"
  do_check
  if [ -z "$bus" ] && [ "$mode" = mesh ]; then
    say "To make this machine a mesh node, follow $am/INSTALL.md, then"
    say "rerun this installer to link the pod from the node's bus."
  fi
  say "Start the lead session on Opus."
  say "Next: set up a Project Space (README, Project Init)."
}

do_uninstall() {
  for l in "$CFG"/agents/swe-*.md "$CFG/skills/swe-pod"; do
    [ -L "$l" ] || continue
    case $(readlink "$l") in "$POD"/*) rm -f "$l"; say "removed $l" ;; esac
  done
  l=$CFG/skills/space-librarian
  if [ -L "$l" ]; then
    case $(readlink "$l") in
      "$DEPS"/*) rm -f "$l"; say "removed $l" ;;
      *) say "kept $l (agent-mesh's own, not fetched by this script)" ;;
    esac
  fi
  if [ -d "$POD/.deps" ]; then rm -rf "$POD/.deps"; say "removed $POD/.deps"; fi
}

bus=$(find_bus)
# On a mesh node the install lives in the bus's swe-pod; check and
# uninstall look there too.
if [ "$action" != install ] && [ -n "$bus" ] && [ -e "$bus/swe-pod/.git" ]
then
  POD=$(CDPATH= cd -P -- "$bus/swe-pod" && pwd)
fi

case $action in
  install) do_install ;;
  check) do_check ;;
  uninstall) do_uninstall ;;
esac
