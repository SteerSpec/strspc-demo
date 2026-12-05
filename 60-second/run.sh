#!/usr/bin/env bash
# 60-second demo: author a rule, publish it, try to rewrite it, watch strspc reject the edit.
# Needs: strspc already installed (the install is not part of the demo), git, sed, perl, awk, and network access the first time.
# strspc realm init caches the schemas it downloads from GitHub; later runs also work offline (SteerSpec/strspc-CLI#367). Times are script wall time (strspc, git, sed and the timer): no strspc install, no human typing or command discovery.
set -euo pipefail

now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }
fmt() { awk -v a="$1" -v b="$2" 'BEGIN { printf "%.2f", b - a }'; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

# Keep the recording free of local identity and paths.
export GIT_AUTHOR_NAME="Demo" GIT_AUTHOR_EMAIL="demo@example.com"
export GIT_COMMITTER_NAME="Demo" GIT_COMMITTER_EMAIL="demo@example.com"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null

TOTAL_START="$(now)"
STEP=0

# run ok "<label>" cmd...   -> runs cmd, must exit 0
# run fail "<label>" cmd... -> runs cmd, must exit non-zero; success is a demo failure
run() {
  local mode="$1" label="$2"; shift 2
  STEP=$((STEP + 1))
  printf '\n[%d] %s\n$ ' "$STEP" "$label"; printf '%q ' "$@"; printf '\n'
  local t0 t1 rc=0 out
  t0="$(now)"
  out="$("$@" 2>&1)" || rc=$?
  t1="$(now)"
  [ -n "$out" ] && printf '%s\n' "$out"
  printf '    (exit %d, %ss)\n' "$rc" "$(fmt "$t0" "$t1")"
  LAST_OUT="$out"
  if [ "$mode" = ok ] && [ "$rc" -ne 0 ]; then
    echo "DEMO FAILED: step $STEP expected exit 0, got $rc" >&2; exit 1
  fi
  if [ "$mode" = fail ] && [ "$rc" -eq 0 ]; then
    echo "DEMO FAILED: step $STEP should have been rejected but exited 0" >&2; exit 1
  fi
}

echo "strspc $(strspc version | awk '/Version/ {print $2}') - 60-second demo"

run ok   "Create a git repo"                git init -q -b main
run ok   "Create a realm"                   strspc realm init --id com.example.demo --title "Demo realm" --dir .
run ok   "Add an entity"                    strspc realm add DEMO --title "Demo entity" --dir .
run ok   "Add a draft rule"                 strspc rule add DEMO --body "The system MUST log every login attempt." --added-by "github:demo" --dir .
run ok   "Publish the rule"                 strspc rule promote DEMO-001 --dir .
run ok   "Validate the realm"               strspc realm validate .
run ok   "Commit the published rule"        sh -c 'git add -A && git commit -qm "publish DEMO-001"'

run ok   "Rewrite the published rule body"  sed -i.bak 's/MUST log every login attempt/MAY log some login attempts/' DEMO.json
rm -f DEMO.json.bak
run fail "Check the change against the base commit (must be rejected)" strspc diff DEMO.json --base HEAD
case "$LAST_OUT" in
  *RD002*) echo "    expected rejection RD002 (published rule body is immutable) seen" ;;
  *) echo "DEMO FAILED: rejection did not include RD002" >&2; exit 1 ;;
esac

TOTAL_END="$(now)"
printf '\nAll %d steps behaved as expected. Total: %ss (excludes the strspc install)\n' "$STEP" "$(fmt "$TOTAL_START" "$TOTAL_END")"
