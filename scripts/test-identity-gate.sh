#!/usr/bin/env bash
#
# Proves the gate catches what it claims to. A gate nobody tested is a
# gate that reports "ok" while a private key sails past, which is worse
# than having no gate at all: it buys false confidence.
#
# Builds a throwaway repo per case, plants one offence, and checks the
# gate fails. Then plants nothing and checks it passes.
set -uo pipefail

GATE="$(cd "$(dirname "$0")" && pwd)/identity-gate.sh"
pass=0
fail=0

run_case() {
  local name="$1" expect="$2"; shift 2
  local dir; dir=$(mktemp -d)
  (
    cd "$dir"
    git init -q -b main
    git config user.name "OpenStrike-Admin"
    git config user.email "1+test@users.noreply.github.com"
    echo "base" > base.txt
    git add -A && git commit -qm "chore: base"
    git branch -q -M main
    git update-ref refs/remotes/origin/main HEAD
    "$@"
    git add -A && git commit -qm "test: case" 2>/dev/null
  ) >/dev/null 2>&1

  local got=0
  ( cd "$dir" && BLOCKED_PATTERN="${BLOCKED_PATTERN:-}" "$GATE" origin/main ) >/dev/null 2>&1 || got=1
  rm -rf "$dir"

  if [ "$got" = "$expect" ]; then
    printf '  \033[32mok\033[0m   %s\n' "$name"; pass=$((pass + 1))
  else
    printf '  \033[31mFAIL\033[0m %s (expected exit %s, got %s)\n' "$name" "$expect" "$got"
    fail=$((fail + 1))
  fi
}

echo "identity gate self-test"

run_case "clean tree passes" 0 \
  bash -c 'echo hello > note.md'

run_case "catches a private key" 1 \
  bash -c 'printf -- "-----BEGIN OPENSSH PRIVATE KEY-----\nabc\n" > leak.pem'

run_case "catches a GitHub token" 1 \
  bash -c 'echo "token: ghp_0123456789abcdefghijklmnopqrstuvwxyz" > cfg.yml'

run_case "catches an AWS key id" 1 \
  bash -c 'echo "AKIAIOSFODNN7EXAMPLE" > cfg.yml'

run_case "catches an rcon password" 1 \
  bash -c 'echo "rcon_password = hunter2" > server.cfg'

run_case "catches a map file" 1 \
  bash -c 'echo x > de_dust2.bsp'

run_case "catches a large file" 1 \
  bash -c 'dd if=/dev/zero of=big.bin bs=1m count=6'

# The blocked-string cases use invented names on purpose. Writing the
# real ones here would put them in a public file, which is the thing the
# check exists to prevent, and would make the gate reject its own test.
export BLOCKED_PATTERN='acme-?corp|roadrunner\.example'

run_case "catches a blocked name in a comment" 1 \
  bash -c 'echo "// ported from the acme-corp client" > notes.js'

run_case "catches a blocked host in a default" 1 \
  bash -c 'echo "ASSETS_URL=https://cdn.roadrunner.example/pack.tar.zst" > Dockerfile'

run_case "catches a blocked name in an identifier" 1 \
  bash -c 'echo "localStorage.acmecorp_id" > app.js'

run_case "allows a blocked name inside a theme" 0 \
  bash -c 'mkdir -p themes/acme && echo "acme-corp" > themes/acme/theme.json'

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
