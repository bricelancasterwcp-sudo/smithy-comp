#!/usr/bin/env bash
# Rebase the smithy delta onto the newest upstream release tag.
# Usage: scripts/sync-upstream.sh [--dry-run]
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if [ $# -gt 0 ] && [ "$1" != "--dry-run" ]; then
  echo "usage: scripts/sync-upstream.sh [--dry-run]" >&2
  exit 1
fi

[ "$(git branch --show-current)" = "smithy" ] || { echo "ERROR: run on the smithy branch" >&2; exit 1; }
git diff --quiet && git diff --cached --quiet || { echo "ERROR: working tree not clean" >&2; exit 1; }

git fetch upstream --tags --quiet
current_base=$(<.smithy-base)
latest_tag=$(gh api repos/niri-wm/niri/releases/latest --jq .tag_name) || { echo "ERROR: failed to query latest release from GitHub" >&2; exit 1; }
[ -n "$latest_tag" ] || { echo "ERROR: latest release tag is empty" >&2; exit 1; }

if [ "$current_base" = "$latest_tag" ]; then
  echo "Already based on $current_base — nothing to do."
  exit 0
fi

git rev-parse -q --verify "$latest_tag^{commit}" >/dev/null || { echo "ERROR: tag $latest_tag not present locally after fetch" >&2; exit 1; }

echo "Rebase plan: $current_base -> $latest_tag" \
  "($(git rev-list --count "$current_base".."$latest_tag") upstream commits)"
if [ "${1:-}" = "--dry-run" ]; then
  echo "(dry run — no changes made)"
  exit 0
fi

git rebase --onto "$latest_tag" "$current_base" smithy || { echo "ERROR: rebase conflict — resolve, run 'git rebase --continue', then manually update .smithy-base to $latest_tag, commit, and re-run build+tests before pushing" >&2; exit 1; }
echo "$latest_tag" > .smithy-base
git add .smithy-base
git commit -m "chore: rebase smithy delta onto $latest_tag"
cargo build --release
cargo test --release
echo "OK: rebased onto $latest_tag, build+tests green."
echo "Review, then: git push --force-with-lease origin smithy"
