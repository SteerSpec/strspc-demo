#!/usr/bin/env bash
# OpenSpec traceability demo: OpenSpec specs cite SteerSpec rules from a versioned realm, and strspc fails when a rule is cited by no spec, when a spec copies a rule instead of citing it, and when a Published rule is edited.
# Needs: strspc already installed (the install is not part of the demo), git, perl, awk, cp, and network access on every run (strspc refs fetches the core rules from GitHub). The openspec CLI is needed only for the optional validation step: when `openspec` is on the PATH the script also runs `openspec validate --strict --all` on the fixtures. Fictional ACME names only.
# strspc realm init caches the schemas it downloads from GitHub. Times are script wall time (strspc, git, cp, perl, OpenSpec when present, and the timer): no strspc install, no human typing or command discovery.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
export FIX="$HERE/fixtures"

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

# expect <code>: the last step's output must contain the diagnostic code or text
expect() {
  case "$LAST_OUT" in
    *"$1"*) echo "    expected finding $1 seen" ;;
    *) echo "DEMO FAILED: output of step $STEP did not include $1" >&2; exit 1 ;;
  esac
}

BODY1="The brake controller MUST apply the brakes within 150 ms of a brake request."
BODY2="The brake controller MUST report a fault when a wheel-speed sensor signal is lost."

# Step 8 helper: copy the OpenSpec project and point strspc at the local rules.
setup_project() {
  cp -R "$FIX/openspec" openspec
  mkdir -p .strspc
  printf '%s\n' \
    'rules:' \
    '  - source: ./rules' \
    '    scope: global' \
    'evaluator:' \
    '  provider: "null"' \
    'refs:' \
    '  coverage:' \
    '    - entities: [BRAKE]' \
    '      files: ["openspec/specs/**"]' > .strspc/config.yaml
}

validate_openspec() {
  if command -v openspec >/dev/null 2>&1; then
    OPENSPEC_TELEMETRY=0 openspec --version
    OPENSPEC_TELEMETRY=0 openspec validate --strict --all
  else
    echo "openspec CLI not installed: validation skipped"
  fi
}

echo "strspc $(strspc version | awk '/Version/ {print $2}') - OpenSpec traceability demo"

run ok   "Create a git repo"                         git init -q -b main
run ok   "Create a realm"                            strspc realm init --id com.acmebrakes.demo --title "ACME Brakes demo realm" --dir rules
run ok   "Add the BRAKE entity"                      strspc realm add BRAKE --title "Brake controller" --dir rules
run ok   "Add rule BRAKE-001"                        strspc rule add BRAKE --body "$BODY1" --added-by github:demo --dir rules
run ok   "Add rule BRAKE-002"                        strspc rule add BRAKE --body "$BODY2" --added-by github:demo --dir rules
run ok   "Publish BRAKE-001"                         strspc rule promote BRAKE-001 --dir rules
run ok   "Publish BRAKE-002"                         strspc rule promote BRAKE-002 --dir rules
run ok   "Copy the OpenSpec project and configure strspc refs" setup_project

run fail "Check citations: the archived change cites BRAKE-099, which does not exist (must be rejected)" strspc refs openspec --strict
expect "RF001: cited rule BRAKE-099"
run ok   "Check citations, excluding the OpenSpec archive" strspc refs openspec --strict --exclude 'openspec/changes/archive/**'

run ok   "Commit the published rules and specs"      sh -c 'git add -A && git commit -qm "publish BRAKE rules and specs"'

run fail "Remove the citation of BRAKE-002 from the spec; no spec cites the rule (must be rejected)" sh -c 'cp "$FIX/uncited/brake-fault-spec.md" openspec/specs/brake-fault/spec.md && strspc refs openspec --strict --exclude "openspec/changes/archive/**"'
expect "RF008"
git checkout -q -- openspec

run fail "Add a spec that copies the BRAKE-001 body instead of citing it (must be rejected)" sh -c 'mkdir -p openspec/specs/copied && cp "$FIX/copied/spec.md" openspec/specs/copied/spec.md && strspc refs openspec --strict --exclude "openspec/changes/archive/**"'
expect "RF007"
rm -rf openspec/specs/copied

run fail "Rewrite the body of Published rule BRAKE-001 and check it against the base commit (must be rejected)" sh -c 'perl -pi -e "s/within 150 ms of a brake request/within 500 ms of a brake request/" rules/BRAKE.json && strspc diff rules/BRAKE.json --base HEAD'
expect "RD002"
git checkout -q -- rules

run ok   "Validate the specs with OpenSpec, when installed" validate_openspec

TOTAL_END="$(now)"
printf '\nAll %d steps behaved as expected. Total: %ss (excludes the strspc install)\n' "$STEP" "$(fmt "$TOTAL_START" "$TOTAL_END")"
