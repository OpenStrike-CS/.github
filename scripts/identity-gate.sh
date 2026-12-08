#!/usr/bin/env bash
#
# Fails on anything that identifies a maintainer, leaks a secret, or
# drops redistributable-only game content into the tree.
#
#   ./scripts/identity-gate.sh [base-ref]
#
# base-ref defaults to origin/main. With no commits to compare it checks
# the working tree instead, so a fresh repo is still covered.
#
# On BLOCKED_PATTERN: real names are never written in this file, which
# is public. The pattern comes from a repository secret, and when that
# secret is unset the check is skipped rather than guessed at.
set -uo pipefail

BASE="${1:-origin/main}"
fail=0

say()  { printf '\n\033[1m%s\033[0m\n' "$*"; }
bad()  { printf '  \033[31mFAIL\033[0m %s\n' "$*"; fail=1; }
ok()   { printf '  \033[32mok\033[0m   %s\n' "$*"; }
skip() { printf '  --   %s\n' "$*"; }

if git rev-parse --quiet "$BASE^{commit}" >/dev/null 2>&1; then
  RANGE="$BASE..HEAD"
  files() { git diff --name-only --diff-filter=ACMR "$RANGE"; }
  added() { git diff --unified=0 "$RANGE" -- . | grep '^+' | grep -v '^+++' || true; }
else
  RANGE=""
  files() { git ls-files; }
  added() { git ls-files -z | xargs -0 cat 2>/dev/null || true; }
fi

say "1. Commit identity"
if [ -n "$RANGE" ]; then
  # GitHub links a commit to an account by its email. A personal address
  # ties the project to a person for as long as the repo exists, and
  # rewriting published history is not a fix anyone enjoys.
  bademail=$(git log --format='%ae%n%ce' "$RANGE" | sort -u \
    | grep -v '@users\.noreply\.github\.com$' || true)
  if [ -n "$bademail" ]; then
    bad "commit email is not a GitHub noreply address:"
    printf '       %s\n' $bademail
    printf '       fix: git config user.email "<id>+<user>@users.noreply.github.com"\n'
  else
    ok "every commit author and committer uses a noreply address"
  fi
else
  skip "no commits to compare against $BASE"
fi

say "2. Blocked strings"
#
# No name is written in this file. Not a maintainer's, not the
# deployment this project grew out of, and not another community or
# their CDN. This script is public, so spelling any of them here would
# publish exactly what the check exists to keep out, and a comment
# naming someone else's service reads as a claim we have no business
# making.
#
# The script knows how to check. The secret says what to block. The
# first version of this gate had the names inline and tripped over
# itself: the gate's own source matched the gate's own pattern.
#
# Set BLOCKED_PATTERN as an organization secret, as an extended regex,
# case insensitive. Unset, this check is skipped rather than guessed at.
#
# themes/ is exempt. A theme is branding by definition, and the names it
# carries are the whole point of it existing.
if [ -n "${BLOCKED_PATTERN:-}" ]; then
  hit=$(files | grep -vE '(^|/)themes/' \
    | while read -r f; do
        [ -f "$f" ] || continue
        grep -Eil "$BLOCKED_PATTERN" "$f" 2>/dev/null
      done || true)
  if [ -n "$hit" ]; then
    bad "a blocked string appears outside themes/:"
    printf '       %s\n' $hit
  else
    ok "no blocked strings"
  fi
else
  skip "BLOCKED_PATTERN unset, nothing to match"
fi

say "3. Secret shapes"
# Deliberately narrow. A gate that cries wolf gets switched off.
secrets_re='-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]{10,}|rcon_?password[[:space:]]*[:=][[:space:]]*[^[:space:]]'
# -e is required: the pattern starts with a dash, and without it grep
# reads "-----BEGIN" as a bundle of flags, errors out, and returns
# non-zero. The check would then report "ok" and never catch anything.
if added | grep -E -e "$secrets_re" >/dev/null; then
  bad "something matching a known secret shape was added"
else
  ok "no known secret shapes"
fi

say "4. Game content"
# Not ours to redistribute. Players bring their own copy of the game.
content=$(files | grep -Ei '\.(bsp|wad|mdl|spr|pak)$|gamedata\.zip' || true)
if [ -n "$content" ]; then
  bad "Valve game content must never be committed:"
  printf '       %s\n' $content
else
  ok "no game content"
fi

say "5. File size"
# A repo people will not clone is a repo people will not fix.
LIMIT=$((5 * 1024 * 1024))
big=$(files | while read -r f; do
        [ -f "$f" ] || continue
        sz=$(wc -c < "$f")
        [ "$sz" -gt "$LIMIT" ] && printf '%s (%s MB)\n' "$f" "$((sz / 1048576))"
      done || true)
if [ -n "$big" ]; then
  bad "over the 5 MB limit:"
  printf '       %s\n' "$big"
else
  ok "every file is under 5 MB"
fi

echo
[ "$fail" -eq 0 ] && { echo "identity gate passed"; exit 0; }
echo "identity gate FAILED"; exit 1
