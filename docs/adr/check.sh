#!/bin/sh
# check.sh — structural gate for docs/adr
#
# Usage:
#   check.sh             validate ADR files that are present; missing files are warnings
#   check.sh --complete  additionally require all of 0001-0016 to exist; missing => exit 1
#
# Per present file (files must match 0NNN-*.md; TEMPLATE.md/README.md/check.sh are not checked):
#   * title line "# NNNN. " matches the filename number
#   * **Status:** line with a valid value + **Date:** line
#   * forward (status proposed): **Ratify at:** / **Revisit if:** / **Review by:** present;
#     alternatives >= 2; <= 30 lines
#   * accepted family / retroactive: **Confidence:** (or **Ratify at:** if ratified) present;
#     '## Implementation state' section present; alternatives >= 1; <= 50 lines
#   * headings in order: Context -> Decision|Proposal -> Alternatives -> Consequences
#     -> [Implementation state] -> Related
#   * "This is the wrong call when:" present and non-empty
#   * a row exists in README.md for the file number, containing the file's status
#
# Exit: 1 on any failed check (or missing file under --complete), 0 otherwise.
# POSIX sh; text tools limited to grep/awk/sed.

set -u

ADR_DIR=$(dirname "$0")
README="$ADR_DIR/README.md"
COMPLETE=0
[ "${1:-}" = "--complete" ] && COMPLETE=1

fail=0
err()  { printf 'check.sh: error: %s\n' "$1"; fail=1; }
warn() { printf 'check.sh: warn:  %s\n' "$1"; }

# ln PATTERN FILE -> line number of first grep -n match, or 0
ln() {
  n=$(grep -n "$1" "$2" 2>/dev/null | sed -n '1p' | sed 's/:.*//')
  if [ -z "$n" ]; then printf '0'; else printf '%s' "$n"; fi
}

check_file() {
  cf=$1
  cbase=${cf##*/}
  cnum=${cbase%%-*}

  # 1. title
  ctitle=$(sed -n '1p' "$cf")
  case "$ctitle" in
    "# $cnum. "*) : ;;
    *) err "$cbase: title line must be '# $cnum. <title>'" ;;
  esac

  # 2. status + date
  cstatus=$(sed -n 's/^\*\*Status:\*\*[[:space:]]*//p' "$cf" | sed -n '1p' | sed 's/[[:space:]]*$//')
  if [ -z "$cstatus" ]; then
    err "$cbase: missing **Status:** line"
    return
  fi
  case "$cstatus" in
    proposed|accepted|"accepted (retroactive)"|withdrawn|deprecated|"superseded by "*|"superseded by"*) : ;;
    *) err "$cbase: invalid status '$cstatus'" ;;
  esac
  [ "$(ln '^\*\*Date:\*\*' "$cf")" != 0 ] || err "$cbase: missing **Date:** line"

  # 3. forward vs accepted-family metadata
  cforward=0
  case "$cstatus" in
    proposed) cforward=1 ;;
  esac
  if [ "$cforward" = 1 ]; then
    for cm in '^\*\*Ratify at:\*\*' '^\*\*Revisit if:\*\*' '^\*\*Review by:\*\*'; do
      [ "$(ln "$cm" "$cf")" != 0 ] || err "$cbase: missing metadata '$cm' (forward ADR)"
    done
    cmaxlines=30
  else
    cok=0
    if grep -q '^\*\*Confidence:\*\* \(documented-at-the-time\|documented-later\|reconstructed\)' "$cf"; then cok=1; fi
    if grep -q '^\*\*Ratify at:\*\*' "$cf"; then cok=1; fi
    [ "$cok" = 1 ] || err "$cbase: missing Confidence line (or Ratify at, if this ADR was ratified)"
    [ "$(ln '^## Implementation state' "$cf")" != 0 ] || err "$cbase: missing '## Implementation state' section"
    cmaxlines=50
  fi

  # 4. headings in order
  lctx=$(ln '^## Context' "$cf")
  ldec=$(ln '^## \(Decision\|Proposal\)$' "$cf")
  lalt=$(ln '^## Alternatives considered' "$cf")
  lcon=$(ln '^## Consequences' "$cf")
  lrel=$(ln '^## Related ADRs' "$cf")
  for ph in "$lctx" "$ldec" "$lalt" "$lcon" "$lrel"; do
    [ "$ph" != 0 ] || err "$cbase: missing a required section heading"
  done
  if [ "$ldec" -gt "$lctx" ] && [ "$lalt" -gt "$ldec" ] && [ "$lcon" -gt "$lalt" ] && [ "$lrel" -gt "$lcon" ]; then
    :
  else
    err "$cbase: section headings out of order"
  fi
  if [ "$cforward" = 0 ]; then
    limp=$(ln '^## Implementation state' "$cf")
    [ "$limp" -gt "$lcon" ] && [ "$limp" -lt "$lrel" ] || err "$cbase: '## Implementation state' must sit between Consequences and Related"
  fi

  # 5. alternatives count
  calts=$(awk '/^## Alternatives considered/ {f=1; next} /^## / {f=0} f && /^[[:space:]]*-/ {n++} END {print n+0}' "$cf")
  cmin=1
  [ "$cforward" = 1 ] && cmin=2
  [ "$calts" -ge "$cmin" ] || err "$cbase: alternatives count $calts < $cmin"

  # 6. "This is the wrong call when:" present and non-empty
  cwline=$(grep 'This is the wrong call when' "$cf" | sed -n '1p')
  if [ -z "$cwline" ]; then
    err "$cbase: missing 'This is the wrong call when:' line"
  else
    crest=$(printf '%s\n' "$cwline" | sed 's/.*wrong call when:[[:space:]*)]*//' | sed 's/[[:space:]]*$//')
    [ -n "$crest" ] || err "$cbase: 'This is the wrong call when:' line is empty"
  fi

  # 7. length limit
  clines=$(grep -c '' "$cf")
  [ "$clines" -le "$cmaxlines" ] || err "$cbase: $clines lines exceeds limit $cmaxlines"

  # 8. README row with matching status
  if [ ! -f "$README" ]; then
    err "$cbase: README.md not found for index check"
  elif ! grep "^| $cnum |" "$README" 2>/dev/null | grep -F "$cstatus" >/dev/null; then
    err "$cbase: README row missing or status mismatch"
  fi
}

# validate present files
for cf in "$ADR_DIR"/0[0-9][0-9][0-9]-*.md; do
  [ -f "$cf" ] || continue
  check_file "$cf"
done

# missing files: warning (default) or error (--complete)
ci=1
while [ "$ci" -le 16 ]; do
  cn=$(printf '%04d' "$ci")
  cfound=0
  for cg in "$ADR_DIR"/$cn-*.md; do
    [ -f "$cg" ] && cfound=1 && break
  done
  if [ "$cfound" = 0 ]; then
    if [ "$COMPLETE" = 1 ]; then
      err "ADR $cn missing"
    else
      warn "ADR $cn missing"
    fi
  fi
  ci=$((ci+1))
done

if [ "$fail" = 1 ]; then
  printf 'check.sh: FAIL\n'
  exit 1
fi
if [ "$COMPLETE" = 1 ]; then cmode=complete; else cmode=default; fi
printf 'check.sh: OK (%s mode)\n' "$cmode"
exit 0
