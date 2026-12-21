#!/bin/sh
# standards.sh: the lead's checks on a Project Space's standards.md at the
# go (docs/standards.md): whether it has been surveyed, the fingerprint of
# a guidance section, and which entries' sources moved since the survey.
# Reads only; fetches nothing (fetch each clone first). POSIX sh; runs with
# BSD and GNU tools.
set -eu

TAB=$(printf '\t')
NL='
'
HERE=$(CDPATH= cd -P -- "$(dirname -- "$0")" && pwd)

usage() {
  cat <<'EOF'
Usage: standards.sh surveyed <standards.md>
       standards.sh fp <file> <section>
       standards.sh stale [--repo <name>=<clone>]... [--branch <name>=<branch>]...
                          [--guidance <file>]... <standards.md>

  surveyed  prints "surveyed: <handle> <UTC>" (exit 0), or
            "unsurveyed: <why>" (exit 1) when the file is missing or has
            no "- surveyed:" line outside comments and fenced code
  fp        prints the section's fingerprint: the first 12 hex digits of
            the sha256 of its lines, heading to the next heading of the
            same or higher level (exit 1 when there is no such section)
  stale     prints one line per entry whose source moved or cannot be
            read, as the standards' definition gives them; exit 0 when
            none, 1 when any
  --repo      a clone of a repo an entry cites; swe-pod defaults to this
              script's own checkout
  --branch    a repo's default branch, when not main; its head is read
              from origin/<branch>, else the local <branch>
  --guidance  an operator guidance file; an entry names it by file name
EOF
}

die() { printf 'standards.sh: %s\n' "$*" >&2; exit 2; }
say() { printf '%s\n' "$*"; }

sha12() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | cut -c1-12
  else
    shasum -a 256 | cut -c1-12
  fi
}

# The section named $1 of the Markdown on stdin, heading line included.
section() {
  W=$1 awk '
    /^[ \t]*(```|~~~)/ { fence = !fence; if (on) print; next }
    !fence && /^#+[ \t]/ {
      lvl = match($0, /[^#]/) - 1
      t = $0
      sub(/^#+[ \t]+/, "", t); sub(/[ \t]+#+[ \t]*$/, "", t)
      sub(/[ \t]+$/, "", t)
      if (on && lvl <= L) exit
      if (!on && t == ENVIRON["W"]) { on = 1; L = lvl }
    }
    on { print }
  '
}

cmd_surveyed() {
  [ $# -eq 1 ] || { usage >&2; exit 2; }
  if [ ! -f "$1" ]; then say "unsurveyed: no $(basename -- "$1")"; exit 1; fi
  utc='^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]Z$'
  line=$(awk -v utc="$utc" '
    {
      c = com
      if (!com && index($0, "<!--")) { com = 1; c = 1 }
      if (com && index($0, "-->")) com = 0
    }
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    c || fence { next }
    /^- surveyed: / {
      v = $0; sub(/^- surveyed: /, "", v); sub(/[ \t]+$/, "", v)
      h = v; sub(/ .*/, "", h); u = v; sub(/^[^ ]* /, "", u)
      if (h ~ /^[A-Za-z0-9][A-Za-z0-9._-]*$/ && u ~ utc) {
        print "surveyed: " v; exit
      }
    }
  ' "$1")
  [ -n "$line" ] || { say "unsurveyed: no surveyed line"; exit 1; }
  say "$line"
}

cmd_fp() {
  [ $# -eq 2 ] || { usage >&2; exit 2; }
  [ -r "$1" ] || die "cannot read $1"
  s=$(section "$2" < "$1")
  if [ -z "$s" ]; then
    printf 'standards.sh: no section "%s" in %s\n' "$2" "$1" >&2
    exit 1
  fi
  section "$2" < "$1" | sha12
}

# The value for key $1 in the name=value lines of $2.
lookup() {
  printf '%s' "$2" | while IFS= read -r kv; do
    case $kv in "$1="*) say "${kv#*=}"; break ;; esac
  done
}

# Prints ok, moved or unreadable for one source.
check_repo() {
  name=$1 path=$2 sha=$3 sec=$4
  clone=$(lookup "$name" "$repos")
  if [ -z "$clone" ] && [ "$name" = swe-pod ]; then clone=$HERE; fi
  [ -n "$clone" ] && git -C "$clone" rev-parse -q --git-dir >/dev/null 2>&1 \
    || { say unreadable; return; }
  b=$(lookup "$name" "$branches"); b=${b:-main}
  if git -C "$clone" rev-parse -q --verify "refs/remotes/origin/$b^{commit}" \
    >/dev/null 2>&1; then
    ref=refs/remotes/origin/$b
  elif git -C "$clone" rev-parse -q --verify "refs/heads/$b^{commit}" \
    >/dev/null 2>&1; then
    ref=refs/heads/$b
  else
    say unreadable; return
  fi
  git -C "$clone" cat-file -e "$sha:$path" 2>/dev/null || { say unreadable; return; }
  if [ -z "$sec" ]; then
    r=0
    git -C "$clone" diff --quiet "$sha" "$ref" -- "$path" 2>/dev/null || r=$?
    case $r in 0) say ok ;; 1) say moved ;; *) say unreadable ;; esac
    return
  fi
  was=$(git -C "$clone" show "$sha:$path" | section "$sec")
  [ -n "$was" ] || { say unreadable; return; }
  a=$(git -C "$clone" show "$sha:$path" | section "$sec" | sha12)
  b=$(git -C "$clone" show "$ref:$path" 2>/dev/null | section "$sec" | sha12)
  if [ "$a" = "$b" ]; then say ok; else say moved; fi
}

check_guidance() {
  file=$1 sec=$2 fp=$3
  found=$(printf '%s' "$guidance" | while IFS= read -r gf; do
    if [ "$gf" = "$file" ] || [ "$(basename -- "$gf")" = "$file" ]; then
      say "$gf"; break
    fi
  done)
  [ -n "$found" ] && [ -r "$found" ] || { say unreadable; return; }
  now=$(section "$sec" < "$found")
  if [ -n "$now" ] && [ "$(section "$sec" < "$found" | sha12)" = "$fp" ]; then
    say ok
  else
    say moved
  fi
}

cmd_stale() {
  repos= branches= guidance=
  while [ $# -gt 0 ]; do
    case $1 in
      --repo) [ $# -ge 2 ] || die "--repo needs <name>=<clone>"
        case $2 in *=*) ;; *) die "--repo needs <name>=<clone>" ;; esac
        repos=$repos$2$NL; shift ;;
      --branch) [ $# -ge 2 ] || die "--branch needs <name>=<branch>"
        case $2 in *=*) ;; *) die "--branch needs <name>=<branch>" ;; esac
        branches=$branches$2$NL; shift ;;
      --guidance) [ $# -ge 2 ] || die "--guidance needs a file"
        guidance=$guidance$2$NL; shift ;;
      -h|--help) usage; exit 0 ;;
      -*) usage >&2; exit 2 ;;
      *) break ;;
    esac
    shift
  done
  [ $# -eq 1 ] || { usage >&2; exit 2; }
  [ -f "$1" ] || die "no file $1"
  # One line per live entry: <n> TAB <title> TAB <source>.
  entries=$(awk -v tab="$TAB" '
    function flush() {
      if (n != "" && !removed) print n tab title tab src
      n = ""; removed = 0; src = ""
    }
    {
      c = com
      if (!com && index($0, "<!--")) { com = 1; c = 1 }
      if (com && index($0, "-->")) com = 0
    }
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    c || fence { next }
    /^#+[ \t]/ {
      flush()
      if ($0 ~ /^### S[0-9]+ /) {
        t = $0; sub(/^### S/, "", t)
        n = t; sub(/ .*/, "", n)
        title = t; sub(/^[0-9]+ +/, "", title); sub(/[ \t]+$/, "", title)
      }
      next
    }
    n != "" && /^- source: / {
      src = $0; sub(/^- source: /, "", src); sub(/[ \t]+$/, "", src)
    }
    n != "" && /^- removed: / { removed = 1 }
    END { flush() }
  ' "$1")
  bad=0
  while IFS="$TAB" read -r n title src; do
    [ -n "$n" ] || continue
    case $src in
      "default, "*) continue ;;
    esac
    q="verbatim, from the operator's guidance, "
    res=unreadable
    case $src in
      "$q"*)
        rest=${src#"$q"}
        file=$(say "$rest" | sed -nE 's/^(.+) "(.+)" #([0-9a-f]{12})$/\1/p')
        sec=$(say "$rest" | sed -nE 's/^(.+) "(.+)" #([0-9a-f]{12})$/\2/p')
        fp=$(say "$rest" | sed -nE 's/^(.+) "(.+)" #([0-9a-f]{12})$/\3/p')
        if [ -n "$file" ]; then res=$(check_guidance "$file" "$sec" "$fp"); fi
        ;;
      *)
        re='^([A-Za-z0-9._-]+):([^@]+)@([0-9a-f]{7,40})(, section "(.+)")?$'
        name=$(say "$src" | sed -nE "s/$re/\\1/p")
        if [ -n "$name" ]; then
          path=$(say "$src" | sed -nE "s/$re/\\2/p")
          sha=$(say "$src" | sed -nE "s/$re/\\3/p")
          sec=$(say "$src" | sed -nE "s/$re/\\5/p")
          # Only the product standards are cited by section; any other
          # product's guidance is no level.
          if [ -z "$sec" ] || [ "$name:$path" = swe-pod:docs/standards.md ]
          then
            res=$(check_repo "$name" "$path" "$sha" "$sec")
          fi
        fi
        ;;
    esac
    case $res in
      ok) ;;
      moved) say "standards stale: S$n $title: $src moved"; bad=1 ;;
      *) say "standards unchecked: S$n $title: $src unreadable"; bad=1 ;;
    esac
  done <<EOF
$entries
EOF
  exit "$bad"
}

[ $# -ge 1 ] || { usage >&2; exit 2; }
c=$1; shift
case $c in
  surveyed) cmd_surveyed "$@" ;;
  fp) cmd_fp "$@" ;;
  stale) cmd_stale "$@" ;;
  -h|--help) usage ;;
  *) usage >&2; exit 2 ;;
esac
