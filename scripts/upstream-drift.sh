#!/usr/bin/env bash
#
# Reports how far each fork has fallen behind the project it came from.
#
#   ./scripts/upstream-drift.sh [--days N]
#
# A fork is cheap insurance against a force-push or a rename. It is also
# a standing obligation: pin against a fork, stop syncing, and you lose
# upstream's security fixes without ever being told. This script is what
# tells you. Without it the fork buys a feeling of control rather than
# the thing itself.
#
# Needs gh, authenticated with read access to the organization.
set -uo pipefail

ORG="${ORG:-OpenStrike-CS}"
WARN_DAYS="${WARN_DAYS:-30}"
[ "${1:-}" = "--days" ] && WARN_DAYS="$2"

stale=0

printf '%-16s %8s  %-12s  %s\n' "FORK" "BEHIND" "OLDEST" "UPSTREAM"
printf '%-16s %8s  %-12s  %s\n' "----" "------" "------" "--------"

for repo in $(gh api "orgs/$ORG/repos?per_page=100" --jq '.[] | select(.fork) | .name' 2>/dev/null); do
  parent=$(gh api "repos/$ORG/$repo" --jq '.parent.full_name' 2>/dev/null)
  branch=$(gh api "repos/$ORG/$repo" --jq '.default_branch' 2>/dev/null)
  [ -z "$parent" ] && continue

  # compare gives the commits the base is missing from the head
  cmp=$(gh api "repos/$parent/compare/$branch...$ORG:$repo:$branch" \
          --jq '{behind: .behind_by, ahead: .ahead_by}' 2>/dev/null)
  behind=$(printf '%s' "$cmp" | sed -n 's/.*"behind":[[:space:]]*\([0-9]*\).*/\1/p')
  [ -z "$behind" ] && behind="?"

  oldest="-"
  if [ "$behind" != "?" ] && [ "$behind" -gt 0 ] 2>/dev/null; then
    # the date of the first commit we are missing says how long this has
    # been drifting, which matters more than the raw count
    oldest=$(gh api "repos/$parent/commits?sha=$branch&per_page=1&page=$behind" \
               --jq '.[0].commit.committer.date[:10]' 2>/dev/null || echo "-")
    if [ "$oldest" != "-" ]; then
      age=$(( ( $(date +%s) - $(date -j -f "%Y-%m-%d" "$oldest" +%s 2>/dev/null \
                                || date -d "$oldest" +%s 2>/dev/null || date +%s) ) / 86400 ))
      [ "$age" -gt "$WARN_DAYS" ] && stale=1
    fi
  fi

  printf '%-16s %8s  %-12s  %s\n' "$repo" "$behind" "$oldest" "$parent"
done

echo
if [ "$stale" -eq 1 ]; then
  echo "A fork has been behind for more than $WARN_DAYS days."
  echo "Sync it, or write down why the pin is held back."
  exit 1
fi
echo "every fork is current enough"
