#!/bin/sh
# access.sh: check, on this machine, the access a SWE Pod needs to a Project
# Space and its code repos (PROCESS.md §11, "Access").
#
# Always probes read access to the space's remote and to each code repo in
# its pod.yaml. --write-space adds a write probe of the space's remote (the
# space's librarian pushes there); --write-code adds a write probe of each
# code repo (the lead and builders push change/<id> there). For each write,
# it checks the checkout, and with --pods the pods folder the task worktrees
# go in, against agent-mesh's git-gate allowlist when a gate is installed,
# and reports any Claude Code permission rule that would stop a commit or
# push. --apply adds missing allowlist lines; run it only on the human's
# yes. Write probes are dry-run pushes to a ref the remote does not
# hold, so nothing is written. POSIX sh; runs with BSD and GNU tools.
set -eu

CAP_S=30                                  # cap on each network probe, in s
PROBE_REF=refs/heads/swe-pod-access-probe
CFG=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
ALLOW=$CFG/mesh-git-allowlist.txt
TAB=$(printf '\t')
NL='
'
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never
TMPD=
space=
repos=
pods=
wspace=0
wcode=0
apply=0
missing=0

usage() {
  cat <<'EOF'
Usage: access.sh --space <checkout> [--write-space] [--write-code]
                 [--repo <checkout>]... [--pods <folder>] [--apply]

  --space        the Project Space checkout; its pod.yaml names the repos
  --write-space  also check write access to the space (its librarian)
  --write-code   also check write access to the code repos (lead, builders)
  --repo         a local clone of a code repo, for the git-gate check
  --pods         the pods folder, for the git-gate check (with --write-code)
  --apply        add missing paths to the git-gate allowlist (on a yes)

Prints one line per item, then READY (exit 0) or NOT READY (exit 1):
  OK <item>   MISSING <item>: <fix>   INFO <item>
EOF
}

say() { printf '%s\n' "$*"; }
die() { printf 'access.sh: %s\n' "$*" >&2; exit 2; }
ok() { say "OK $*"; }
info() { say "INFO $*"; }
miss() { say "MISSING $*"; missing=$((missing + 1)); }
cleanup() { if [ -n "$TMPD" ]; then rm -rf "$TMPD"; fi; }
trap cleanup EXIT
trap 'exit 1' INT TERM

while [ $# -gt 0 ]; do
  case $1 in
    --space) [ $# -ge 2 ] || die "--space needs a path"; space=$2; shift ;;
    --repo) [ $# -ge 2 ] || die "--repo needs a path"
      repos=$repos$2$NL; shift ;;
    --pods) [ $# -ge 2 ] || die "--pods needs a path"; pods=$2; shift ;;
    --write-space) wspace=1 ;;
    --write-code) wcode=1 ;;
    --apply) apply=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done
[ -n "$space" ] || { usage >&2; exit 2; }
[ -f "$space/pod.yaml" ] || die "$space has no pod.yaml"
space=$(CDPATH= cd -P -- "$space" && pwd)
TMPD=$(mktemp -d "${TMPDIR:-/tmp}/swe-pod-access.XXXXXX")

# A URL as shown: any user or token before the host dropped.
show() { printf '%s' "$1" | sed -E 's#^([A-Za-z][A-Za-z0-9+.-]*://)[^/@]*@#\1#'; }

# Run a command with a time cap, in s.
capped() {
  s=$1; shift
  "$@" &
  p=$!
  ( sleep "$s"; kill "$p" 2>/dev/null ) &
  w=$!
  r=0
  wait "$p" || r=$?
  kill "$w" 2>/dev/null || :
  wait "$w" 2>/dev/null || :
  return "$r"
}

probe_read() {
  capped "$CAP_S" git ls-remote "$1" >/dev/null 2>&1
}

PROBE=
probe_write() {
  if [ -z "$PROBE" ]; then
    mkdir -p "$TMPD/nohooks"
    git init -q --template= "$TMPD/probe" >/dev/null 2>&1
    git -C "$TMPD/probe" -c core.hooksPath="$TMPD/nohooks" \
      -c commit.gpgsign=false -c user.name=swe-pod-access \
      -c user.email=swe-pod-access@example.invalid \
      commit -q --allow-empty -m "Access probe" >/dev/null 2>&1
    PROBE=$TMPD/probe
  fi
  r=0
  capped "$CAP_S" git -C "$PROBE" -c core.hooksPath="$TMPD/nohooks" \
    push --dry-run --porcelain "$1" "HEAD:$PROBE_REF" \
    >"$TMPD/push.out" 2>/dev/null || r=$?
  [ "$r" -eq 0 ] && return 0
  # A remote that holds the probe ref refuses only after taking the push
  # request, which shows write access too.
  [ "$r" -eq 1 ] && grep -Eq "^!${TAB}HEAD:$PROBE_REF${TAB}\[rejected\]" \
    "$TMPD/push.out"
}

check_url() {  # check_url <url> <write 0|1> <what>
  u=$(show "$1")
  if ! probe_read "$1"; then
    miss "read $u: give this machine's git credential read access to $3"
    return 0
  fi
  ok "read $u"
  [ "$2" -eq 1 ] || return 0
  if probe_write "$1"; then
    ok "write $u"
  else
    miss "write $u: give this machine's git credential write access to $3"
  fi
}

# The git gate, when installed: a PreToolUse hook running git-gate, with
# its allowlist of repo paths. A path is allowed when it equals, or sits
# under, a listed path, as the gate decides.
gate_on() {
  for f in "$CFG/settings.json" "$CFG/settings.local.json"; do
    [ -f "$f" ] && grep -q 'git-gate' "$f" && return 0
  done
  return 1
}

allowed() {
  [ -f "$ALLOW" ] || return 1
  while IFS= read -r l || [ -n "$l" ]; do
    case $l in ''|'#'*) continue ;; esac
    r=$(CDPATH= cd -P -- "$l" 2>/dev/null && pwd) || r=$l
    case $1 in "$r"|"$r"/*) return 0 ;; esac
  done < "$ALLOW"
  return 1
}

check_gate() {  # check_gate <checkout>
  p=$(CDPATH= cd -P -- "$1" 2>/dev/null && pwd) || {
    miss "gate $1: no such folder"; return 0; }
  if allowed "$p"; then
    ok "gate $p"
  elif [ "$apply" -eq 1 ]; then
    printf '%s\n' "$p" >> "$ALLOW"
    ok "gate $p (added to $ALLOW)"
  else
    miss "gate $p: add it to $ALLOW (rerun with --apply on the human's yes)"
  fi
}

# Claude Code permission rules that would stop the pod's own git commands:
# deny or ask rules, in the user and local settings, that match one.
check_harness() {
  if ! command -v python3 >/dev/null 2>&1; then
    info "harness not checked: no python3"
    return 0
  fi
  cat > "$TMPD/harness.py" <<'EOF'
import json, re, sys
# The commands the pod runs: commits and pushes to change/<id>, the
# librarian's push of the space's main, and the lead's merge on the human's
# word, a fast-forward push of the branch head and the branch's delete.
CMDS = ["git add -- f", "git -C /r add -- f",
        "git commit -m m -- f", "git -C /r commit -m m -- f",
        "git push origin change/c", "git -C /r push origin change/c",
        "git -C /r push origin HEAD:main",
        "git -C /r push origin 0abc123:refs/heads/main",
        "git -C /r push origin --delete change/c"]
def rx(rule):
    body = rule[len("Bash("):-1].strip()
    if body.endswith(":*"):
        body = body[:-2] + "*"
    return re.compile("^" + ".*".join(map(re.escape, body.split("*"))) + "$")
for path in sys.argv[1:]:
    try:
        perms = json.load(open(path)).get("permissions") or {}
    except (OSError, ValueError):
        continue
    for kind in ("deny", "ask"):
        for rule in perms.get(kind) or []:
            rule = str(rule)
            if rule == "Bash" or (rule.startswith("Bash(") and
                                  rule.endswith(")") and
                                  any(rx(rule).match(c) for c in CMDS)):
                print("%s %s %s" % (kind, path, rule))
EOF
  out=$(python3 -I "$TMPD/harness.py" "$CFG/settings.json" \
    "$CFG/settings.local.json") || out=
  if [ -z "$out" ]; then
    ok "harness: no rule stops git commit or push"
    return 0
  fi
  printf '%s\n' "$out" | while read -r kind path rule; do
    say "MISSING harness $kind rule $rule in $path: remove or narrow it"
  done
  missing=$((missing + $(printf '%s\n' "$out" | wc -l)))
}

# The space's remote, then each code repo's, from pod.yaml.
url=$(git -C "$space" remote get-url origin 2>/dev/null) || url=
if [ -n "$url" ]; then
  check_url "$url" "$wspace" "the Project Space's repo"
else
  miss "read space: $space has no origin remote"
fi
row='^  ([A-Za-z0-9._-]+):[[:space:]]*\{remote:[[:space:]]*"([^"]+)".*'
sed -n -E "s/$row/\\1 \\2/p" "$space/pod.yaml" > "$TMPD/repos"
[ -s "$TMPD/repos" ] || info "pod.yaml names no code repo"
while read -r key u; do
  check_url "$u" "$wcode" "$key"
done < "$TMPD/repos"

if [ "$wspace" -eq 1 ] || [ "$wcode" -eq 1 ]; then
  if gate_on; then
    [ "$wspace" -eq 1 ] && check_gate "$space"
    if [ "$wcode" -eq 1 ]; then
      if [ -n "$repos" ]; then
        printf '%s' "$repos" | while IFS= read -r r; do
          [ -n "$r" ] && check_gate "$r"
        done > "$TMPD/gate.out"
        cat "$TMPD/gate.out"
        missing=$((missing + $(grep -c '^MISSING' "$TMPD/gate.out" || :)))
      else
        info "gate for code checkouts not checked: pass each with --repo"
      fi
      if [ -n "$pods" ]; then
        check_gate "$pods"
      else
        info "gate for the pods folder not checked: pass it with --pods"
      fi
    fi
  else
    info "gate: none installed"
  fi
  check_harness
fi

if [ "$missing" -eq 0 ]; then say "READY"; exit 0; fi
say "NOT READY: $missing missing"
exit 1
