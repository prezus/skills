#!/usr/bin/env bash
# Report changes to tool-managed skills (see "Tool-managed skills" in README.md).
#
# Tools such as Rex and Plannotator write these skills into skills/ through the
# ~/.claude/skills and ~/.agents/skills symlinks. They are gitignored, so git does not
# show when a tool changes them. This script compares them against tool-skills.lock.
#
#   scripts/check-tool-skills.sh            report changes; exit 1 if anything changed
#   scripts/check-tool-skills.sh --update   accept the current files and rewrite the lock
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
lock=tool-skills.lock
patterns=(skills/rex skills/plannotator-*)

hash_files() {
  local dirs=()
  for p in "${patterns[@]}"; do [ -d "$p" ] && dirs+=("$p"); done
  [ ${#dirs[@]} -eq 0 ] && return 0
  find "${dirs[@]}" -type f ! -name .DS_Store -print0 | sort -z | xargs -0 shasum -a 256
}

if [ "${1:-}" = "--update" ]; then
  hash_files > "$lock"
  echo "Wrote $lock ($(wc -l < "$lock" | tr -d ' ') files). Commit it."
  exit 0
fi

status=0

echo "== rex skill status"
if command -v rex >/dev/null 2>&1; then
  rex_out=$(rex skill status 2>&1) || true
  echo "$rex_out"
  if echo "$rex_out" | grep -qE '^\s+(skill|hook)\s+(outdated|missing|foreign|unreadable)'; then
    echo "!! Rex reports a problem. Run 'rex skill setup' (avoid --force unless you checked why)."
    status=1
  fi
else
  echo "rex not installed; skipped"
fi

echo
echo "== tool-managed skill files vs $lock"
if [ ! -f "$lock" ]; then
  echo "!! $lock is missing. Run: $0 --update"
  exit 1
fi
if diff -u "$lock" <(hash_files) > /tmp/tool-skills.$$.diff; then
  echo "no changes"
else
  echo "!! changed since the lock (- locked, + now):"
  grep -E '^[-+][0-9a-f]' /tmp/tool-skills.$$.diff | sed 's/^/   /'
  echo "Review the files, then run: $0 --update"
  status=1
fi
rm -f /tmp/tool-skills.$$.diff

echo
echo "== skill folders that are neither tracked nor ignored"
untracked=$(git status --porcelain --untracked-files=normal -- skills | awk '$1 == "??" {print $2}')
if [ -n "$untracked" ]; then
  echo "$untracked" | sed 's/^/   /'
  echo "!! A tool may have installed a new skill here. Vendor it, ignore it, or remove it."
  status=1
else
  echo "none"
fi

exit $status
