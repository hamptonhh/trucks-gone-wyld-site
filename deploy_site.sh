#!/usr/bin/env bash
# Publish the Trucks Gone Wyld site (public repo + GitHub Pages).
# Run from this folder:  bash deploy_site.sh
set -euo pipefail

REPO="trucks-gone-wyld-site"

if [ ! -d .git ]; then
  git init -b main
fi
git add -A
git diff --cached --quiet || git commit -m "Trucks Gone Wyld site + privacy policy"

if git remote get-url origin >/dev/null 2>&1; then
  git push -u origin main
else
  # Public on purpose: this is the brand page + privacy policy the API audit links to.
  gh repo create "$REPO" --public --source=. --remote=origin --push
fi

OWNER=$(gh repo view --json owner -q .owner.login)
gh api "repos/${OWNER}/${REPO}/pages" -f "source[branch]=main" -f "source[path]=/" 2>/dev/null \
  || echo "  (Pages already enabled)"

echo
echo "== Finished =="
echo "Site:           https://${OWNER}.github.io/${REPO}/"
echo "Privacy policy: https://${OWNER}.github.io/${REPO}/privacy.html"
echo "Pages can take 1-2 minutes to go live after first enable."
