#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

REPO_URL="${1:-}"
if [[ -z "$REPO_URL" ]]; then
  echo "Usage: ./push_to_github.sh https://github.com/<your-username>/macintosh-retro-savers.git"
  exit 1
fi

if [[ ! -d .git ]]; then
  git init -b main
fi

git add .
if ! git diff --cached --quiet; then
  git commit -m "feat: add 4 retro Macintosh-inspired macOS screensavers with auto-build workflow"
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REPO_URL"
else
  git remote add origin "$REPO_URL"
fi

git push -u origin main
echo ""
echo "Pushed! GitHub Actions will now compile all 4 .saver bundles automatically."
