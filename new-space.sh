#!/bin/sh
# new-space.sh: set up the Project Space of a SWE Pod project.
#
# Makes the space's remote (a private GitHub repo by default, or a local
# bare repo), seeds it from templates/space/ with a filled-in space.yaml and
# pod.yaml, makes the seed commit and pushes it. The space keeps no copy of
# PROCESS.md and pins no version: every space follows the installed swe-pod.
# On a mesh
# node it then mounts the space in the bus (submodule and spaces.yaml, one
# commit, pushed); otherwise it clones it beside the first code repo, never
# inside another repo's work tree. It makes the pods folder, where each
# task's worktree goes, and adds it, the space and the code checkouts to
# agent-mesh's git-gate allowlist when one exists. A step already done is
# skipped, so a rerun resumes.
# POSIX sh; runs with BSD and GNU tools.
set -eu

POD=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd)
CFG=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
ALLOW=$CFG/mesh-git-allowlist.txt
LIB_REL=skills/space-librarian
NL='
'
TMP=
name=
title=
owner=
vis=shared
remote=
gh=
use_local=no
path=
pods=$HOME/pods
lib=none
mesh=auto
dry=no
repos=
deps=

usage() {
  cat <<'EOF'
Usage: new-space.sh --name <name> --repo <path> [--repo <path> ...]
         [--depends <repo>:<repo>[,<repo>]] [--title <text>]
         [--owner <handle>] [--visibility private|shared|public]
         [--github <owner>/<repo> | --remote <url> | --local]
         [--path <checkout>] [--pods <path>] [--librarian <role>]
         [--no-mesh] [--dry-run]

  --name        the project: proj:<name>, lowercase letters, digits, hyphens
  --repo        a local clone of a code repo, with origin set; repeatable.
                Its key in pod.yaml is the repo's name on origin; its
                branch: is origin's default branch when that is not main
  --depends     merge order: "fvm:qutil" merges qutil before fvm; repeatable
  --title       one line on what the project builds (default: the name)
  --owner       the accountable human handle (default: your gh login)
  --visibility  space.yaml visibility (default: shared)
  --github      the GitHub repo to create or use
                (default: <gh login>/<name>-space, private)
  --remote      use this existing, empty or seeded, git remote instead
  --local       use a local bare repo, <checkout>.git (not on a mesh)
  --path        the checkout (default: beside the first code repo; on a
                mesh always <bus>/spaces/proj-<name>); never inside
                another repo's work tree
  --pods        the folder task worktrees go in, made if missing and put
                on the git gate's allowlist (default: ~/pods)
  --librarian   on a mesh, the role that gatekeeps the space as its
                only writer (default none: open to every agent)
  --no-mesh     treat this machine as no mesh node
  --dry-run     print the plan and change nothing
EOF
}

say() { printf '%s\n' "$*"; }
die() { printf 'new-space.sh: %s\n' "$*" >&2; exit 1; }
cleanup() { if [ -n "$TMP" ]; then rm -rf "$TMP"; fi; }
# Run a command silently; show its output only if it fails.
quiet() { o=$("$@" 2>&1) || { printf '%s\n' "$o" >&2; return 1; }; }
trap cleanup EXIT
trap 'exit 1' INT TERM

need() { [ $# -ge 2 ] || die "$1 needs a value"; }
while [ $# -gt 0 ]; do
  case $1 in
    --name) need "$@"; name=$2; shift ;;
    --title) need "$@"; title=$2; shift ;;
    --owner) need "$@"; owner=$2; shift ;;
    --visibility) need "$@"; vis=$2; shift ;;
    --repo) need "$@"; repos=$repos$2$NL; shift ;;
    --depends) need "$@"; deps=$deps$2$NL; shift ;;
    --github) need "$@"; gh=$2; shift ;;
    --remote) need "$@"; remote=$2; shift ;;
    --local) use_local=yes ;;
    --path) need "$@"; path=$2; shift ;;
    --pods) need "$@"; pods=$2; shift ;;
    --librarian) need "$@"; lib=$2; shift ;;
    --no-mesh) mesh=no ;;
    --dry-run) dry=yes ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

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

# Escape $1 for the replacement side of a sed s|||.
esc() { printf '%s' "$1" | sed 's/[\\|&]/\\&/g'; }

# Absolute path of $1, which need not exist yet.
abspath() {
  case $1 in /*) p=$1 ;; *) p=$PWD/$1 ;; esac
  d=$(dirname -- "$p")
  if [ -d "$d" ]; then
    printf '%s/%s\n' "$(CDPATH= cd -P -- "$d" && pwd)" "$(basename -- "$p")"
  else
    printf '%s\n' "$p"
  fi
}

# True when $1, which need not exist, would sit inside a git work tree: the
# nearest folder above it that exists is in one.
in_repo() {
  d=$(dirname -- "$1")
  while [ ! -d "$d" ]; do d=$(dirname -- "$d"); done
  git -C "$d" rev-parse --is-inside-work-tree >/dev/null 2>&1
}

# --- Check the inputs and work out the plan.

[ -n "$name" ] || { usage >&2; die "--name is required"; }
case $name in
  *[!a-z0-9-]*|-*|'') die "--name: lowercase letters, digits and hyphens" ;;
esac
case $vis in
  private|shared|public) ;;
  *) die "--visibility: private, shared or public" ;;
esac
case $title in *"$NL"*) die "--title is one line" ;; esac
[ -n "$title" ] || title=$name
[ -n "$repos" ] || die "name at least one code repo with --repo <path>"
n_set=0
[ -z "$gh" ] || n_set=$((n_set + 1))
[ -z "$remote" ] || n_set=$((n_set + 1))
[ "$use_local" = no ] || n_set=$((n_set + 1))
[ "$n_set" -le 1 ] || die "give at most one of --github, --remote, --local"

# Each code repo: its key, local path, origin URL and default branch, one
# line each, tab-separated.
TAB=$(printf '\t')
rows=
keys=
first=
old_ifs=$IFS
IFS=$NL
for r in $repos; do
  IFS=$old_ifs
  [ -d "$r" ] || die "--repo $r: no such folder"
  r=$(CDPATH= cd -P -- "$r" && pwd)
  top=$(git -C "$r" rev-parse --show-toplevel 2>/dev/null) ||
    die "--repo $r: not a git repo"
  [ "$(CDPATH= cd -P -- "$top" && pwd)" = "$r" ] ||
    die "--repo $r: not the top of its repo ($top)"
  url=$(git -C "$r" remote get-url origin 2>/dev/null) ||
    die "--repo $r: no origin remote; pod.yaml needs each repo's remote"
  # pod.yaml is committed and shared: drop any user or token in the URL.
  url=$(printf '%s' "$url" | sed -E 's#^([A-Za-z][A-Za-z0-9+.-]*://)[^/@]*@#\1#')
  # The key is the repo's name on its remote.
  k=$(basename -- "$url")
  k=${k%.git}
  case $k in ''|*[!A-Za-z0-9._-]*) die "--repo $r: cannot name it from $url" ;; esac
  case " $keys " in *" $k "*) die "two code repos named $k" ;; esac
  keys="$keys $k"
  br=$(git -C "$r" symbolic-ref -q --short refs/remotes/origin/HEAD) || br=
  br=${br#origin/}
  if [ -z "$br" ]; then
    for b in main master; do
      if git -C "$r" rev-parse -q --verify "refs/remotes/origin/$b" \
        >/dev/null; then
        br=$b; break
      fi
    done
  fi
  [ -n "$br" ] || die "--repo $r: no default branch on origin"
  rows=$rows$k$TAB$r$TAB$url$TAB$br$NL
  [ -n "$first" ] || first=$r
  IFS=$NL
done
IFS=$old_ifs

# Merge order, as pod.yaml's depends: {a: [b, c], d: [e]}.
depends=
order=
IFS=$NL
for d in $deps; do
  IFS=$old_ifs
  a=${d%%:*}
  bs=${d#*:}
  [ "$a" != "$d" ] && [ -n "$bs" ] || die "--depends $d: use <repo>:<repo>"
  case " $keys " in *" $a "*) ;; *) die "--depends: no code repo $a" ;; esac
  list=
  old2=$IFS
  IFS=,
  for b in $bs; do
    case " $keys " in *" $b "*) ;; *) die "--depends: no code repo $b" ;; esac
    [ "$b" != "$a" ] || die "--depends: $a cannot depend on itself"
    list=${list:+$list, }$b
  done
  IFS=$old2
  depends=${depends:+$depends, }"$a: [$list]"
  order=${order:+$order; }"$list before $a"
  IFS=$NL
done
IFS=$old_ifs

bus=
[ "$mesh" = no ] || bus=$(find_bus)
if [ -n "$bus" ]; then
  [ -z "$path" ] || die "--path: on a mesh the space mounts at $bus/spaces/proj-$name"
  [ "$use_local" = no ] ||
    die "--local: on a mesh the other nodes cannot reach a local repo"
  sub=spaces/proj-$name
  path=$bus/$sub
else
  [ -n "$path" ] || path=$(dirname -- "$first")/$name-space
  path=$(abspath "$path")
  ! in_repo "$path" || die "$(dirname -- "$path") is in a git work tree;" \
    "pass --path <checkout> outside any repo"
fi
pods=$(abspath "$pods")
! in_repo "$pods" || die "$(dirname -- "$pods") is in a git work tree;" \
  "pass --pods <path> outside any repo"
[ ! -e "$pods" ] || [ -d "$pods" ] || die "--pods $pods: not a folder"

have_gh() { command -v gh >/dev/null 2>&1; }
if [ -z "$owner" ]; then
  have_gh && owner=$(gh api user --jq .login 2>/dev/null) || owner=
  [ -n "$owner" ] || die "--owner: no gh login to default to"
fi

if [ "$use_local" = yes ]; then
  remote=$path.git
  rkind="local bare repo"
  [ -d "$remote" ] && rkind="$rkind (exists)"
elif [ -n "$remote" ]; then
  rkind="existing remote"
else
  have_gh || die "gh is not installed; pass --remote <url> or --local"
  if [ -z "$gh" ]; then
    login=$(gh api user --jq .login 2>/dev/null) ||
      die "gh is not logged in; run gh auth login, or pass --remote or --local"
    gh=$login/$name-space
  fi
  remote=https://github.com/$gh
  ghvis=private
  [ "$vis" != public ] || ghvis=public
  if gh repo view "$gh" >/dev/null 2>&1; then
    rkind="GitHub repo $gh (exists)"
    gh_new=no
  else
    rkind="new $ghvis GitHub repo $gh"
    gh_new=yes
  fi
fi

seeded=no
if [ "$use_local" = no ] || [ -d "$remote" ]; then
  heads=$(git ls-remote --heads "$remote" 2>/dev/null) || heads=
  case $heads in
    *refs/heads/main*) seeded=yes ;;
    ?*) die "$remote has branches but no main; a Project Space has only main" ;;
  esac
fi

# Refuse a checkout path that is taken, before changing anything.
if [ -n "$bus" ]; then
  if [ -e "$path" ] &&
    ! git -C "$bus" config -f .gitmodules "submodule.$sub.path" >/dev/null 2>&1
  then
    die "$path exists but the bus does not mount it; move it aside"
  fi
elif [ -e "$path" ]; then
  u=$(git -C "$path" remote get-url origin 2>/dev/null) || u=
  [ "$u" = "$remote" ] ||
    die "$path exists and is not a clone of $remote; move it aside"
fi

# Paths to add to the git-gate allowlist: those not already covered.
covered() {
  while IFS= read -r line; do
    case $line in ''|'#'*) continue ;; esac
    case $1/ in "$line"/*) return 0 ;; esac
  done < "$ALLOW"
  return 1
}
allow=
if [ -f "$ALLOW" ]; then
  for p in "$path" "$pods" $(printf '%s' "$rows" | cut -f 2); do
    covered "$p" || allow=$allow$p$NL
  done
fi

# --- The plan.

say "Project Space proj:$name"
say "  title:      $title"
say "  owners:     [$owner]   visibility: $vis"
say "  remote:     $remote"
say "              $rkind$([ "$seeded" = yes ] && echo ', already seeded')"
if [ -n "$bus" ]; then
  say "  checkout:   $path"
  say "              mounted in the bus at $sub, librarian role: $lib"
else
  say "  checkout:   $path"
fi
say "  code repos:"
printf '%s' "$rows" | while IFS=$TAB read -r k r u b; do
  say "    $k  $u  branch $b  ($r)"
done
say "  merge order: ${order:-none}"
say "  pods folder: $pods$([ -d "$pods" ] || echo ', made by a yes')"
if [ ! -f "$ALLOW" ]; then
  say "  git gate:   none on this machine"
elif [ -n "$allow" ]; then
  say "  git gate:   adds to $ALLOW:"
  printf '%s' "$allow" | sed 's/^/    /'
else
  say "  git gate:   every path already allowed"
fi
if [ "$dry" = yes ]; then say "dry run: nothing changed"; exit 0; fi

# --- 1. The remote.

if [ "$use_local" = yes ] && [ ! -d "$remote" ]; then
  say "creating the local bare repo $remote"
  mkdir -p "$(dirname -- "$remote")"
  quiet git init -q --bare "$remote"
  quiet git -C "$remote" symbolic-ref HEAD refs/heads/main
elif [ -n "$gh" ] && [ "$gh_new" = yes ]; then
  say "creating the $ghvis GitHub repo $gh"
  quiet gh repo create "$gh" "--$ghvis" \
    --description "Project Space for proj:$name"
fi

# --- 2. The seed commit.

if [ "$seeded" = no ]; then
  say "seeding the space"
  TMP=$(mktemp -d "${TMPDIR:-/tmp}/new-space.XXXXXX")
  s=$TMP/space
  quiet git init -q "$s"
  quiet git -C "$s" symbolic-ref HEAD refs/heads/main
  cp -R "$POD/templates/space/." "$s/"
  N=$(esc "$name")
  T=$(esc "$title")
  O=$(esc "$owner")
  sed -e "s|<project>|$N|g" \
      -e "s|<one-line title of the project>|$T|" \
      -e "s|^visibility: [a-z]*|visibility: $vis|" \
      -e "s|\[<handle>\]|[$O]|" \
      "$POD/templates/space/space.yaml" > "$s/space.yaml"
  for f in README.md AGENTS.md standards.md; do
    sed -e "s|<project>|$N|g" \
        -e "s|<one sentence on what the project builds>|$T|" \
        "$POD/templates/space/$f" > "$s/$f"
  done
  {
    say "pod: 1"
    say "project: $name"
    say "repos:"
    printf '%s' "$rows" | while IFS=$TAB read -r k r u b; do
      if [ "$b" = main ]; then
        say "  $k: {remote: \"$u\"}"
      else
        say "  $k: {remote: \"$u\", branch: $b}"
      fi
    done
    if [ -n "$order" ]; then
      say "depends: {$depends}    # merge order: $order"
    else
      say "depends: {}"
    fi
  } > "$s/pod.yaml"
  quiet git -C "$s" add -A
  quiet git -C "$s" commit -q -m "Start the Project Space"
  quiet git -C "$s" remote add origin "$remote"
  quiet git -C "$s" push -q -u origin main
  say "pushed the seed commit to $remote"
fi

# --- 3. The checkout.

# Push the bus's last commit, rebasing once if another node pushed first.
push_bus() {
  quiet git -C "$bus" push -q && return 0
  quiet git -C "$bus" pull -q --rebase --autostash &&
    quiet git -C "$bus" push -q
}

if [ -n "$bus" ]; then
  SY=$bus/spaces.yaml
  mounted=no
  git -C "$bus" config -f .gitmodules "submodule.$sub.path" >/dev/null 2>&1 &&
    mounted=yes
  listed=no
  [ -f "$SY" ] && grep -q "id: proj:$name[,} ]" "$SY" && listed=yes
  if [ "$mounted" = no ]; then
    say "mounting the space in the bus at $sub"
    quiet git -C "$bus" submodule add -q -b main "$remote" "$sub"
    quiet git -C "$bus" config -f .gitmodules "submodule.$sub.ignore" all
  fi
  if [ "$listed" = no ]; then
    line="  - {id: proj:$name, path: $sub, access: rw, librarian: $lib}"
    if [ ! -f "$SY" ]; then
      printf 'spaces:\n%s\n' "$line" > "$SY"
    elif grep -q '^spaces: *\[\] *$' "$SY"; then
      awk -v l="$line" '/^spaces: *\[\] *$/ {print "spaces:"; print l; next}
        {print}' "$SY" > "$SY.new" && mv "$SY.new" "$SY"
    elif grep -q '^spaces: *$' "$SY"; then
      awk -v l="$line" '{print} /^spaces: *$/ {print l}' "$SY" \
        > "$SY.new" && mv "$SY.new" "$SY"
    else
      die "$SY has no 'spaces:' line to list the space under"
    fi
  fi
  if [ "$mounted" = no ] || [ "$listed" = no ]; then
    quiet git -C "$bus" commit -q -m "mount space proj-$name" \
      -- .gitmodules "$sub" spaces.yaml
    if push_bus; then
      say "pushed the mount; other nodes get it on their next pull"
    else
      say "committed the mount but could not push it; other nodes need it:"
      say "  git -C $bus pull --rebase && git -C $bus push"
    fi
  fi
  if [ ! -e "$path/.git" ]; then
    quiet git -C "$bus" submodule update -q --init -- "$sub"
  fi
  if [ -z "$(git -C "$path" symbolic-ref -q HEAD)" ]; then
    quiet git -C "$path" checkout -q -B main origin/main
  fi
elif [ -e "$path" ]; then
  say "using the existing checkout $path"
else
  say "cloning the space into $path"
  quiet git clone -q "$remote" "$path"
fi

# --- 4. The pods folder and the git gate.

if [ ! -d "$pods" ]; then
  mkdir -p "$pods"
  say "made the pods folder $pods"
fi
if [ -n "$allow" ]; then
  { say ""
    say "# Project Space proj:$name, its code repos and pods (new-space.sh)"
    printf '%s' "$allow"; } >> "$ALLOW"
  say "added $(printf '%s' "$allow" | wc -l | tr -d ' ') path(s) to $ALLOW"
fi

say "ready: $path"
[ -z "$bus" ] || say "any session on the mesh can now \"load $name\""
say "Next: open Claude Code there and say \"start a pod: <what you want>\"."
