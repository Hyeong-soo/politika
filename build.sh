#!/usr/bin/env bash
# build.sh — regenerate data.json from the main branch's git log
# Run this from the root of the politika repo (main branch checkout),
# then copy data.json to the gh-pages branch and push.
#
# Usage:
#   cd /path/to/politika          # main branch checkout
#   bash .claude/worktrees/.../build.sh  # or wherever this file lives
#   git checkout gh-pages
#   # paste data.json, commit, push

set -euo pipefail

REPO_DIR="${1:-$(git rev-parse --show-toplevel)}"
OUTPUT="${2:-data.json}"

echo "Extracting DAG from: $REPO_DIR (branch: main)" >&2

git -C "$REPO_DIR" log main --format='%H|%P|%an|%aI|%s' \
  | python3 -c "
import sys, json

EXCLUDE = {'docs', 'chore', 'meta'}
KIND_MAP = {'event': 'event', 'law': 'law', 'initial': 'initial'}

commits = []
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    parts = line.split('|', 4)
    sha, parents_raw, author, date, subject = parts
    parents = parents_raw.split() if parents_raw else []
    prefix = subject.split(':')[0].lower()
    if prefix in EXCLUDE:
        continue
    kind = KIND_MAP.get(prefix)
    if kind is None:
        continue
    commits.append({
        'sha': sha,
        'parents': parents,
        'author': author,
        'date': date,
        'subject': subject,
        'kind': kind
    })

print(json.dumps(commits, ensure_ascii=False, indent=2))
" > "$OUTPUT"

echo "Written $(python3 -c "import json; d=json.load(open('$OUTPUT')); print(len(d))") nodes to $OUTPUT" >&2
