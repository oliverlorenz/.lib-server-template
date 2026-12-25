#!/usr/bin/env bash
# Run once in a repository generated from oliverlorenz/.lib-server-template:
# replaces the placeholders, removes template-only files, adds the library and
# commits the result. scripts/create-server.sh does all of this in one command.
#
# Usage: scripts/init-from-template.sh <lib-name>   (e.g. lib-nextcloud)

set -euo pipefail

LIB_NAME="${1:?Usage: $0 <lib-name>}"

cd "$(git rev-parse --show-toplevel)"

REPO_NAME="$(basename -s .git "$(git remote get-url origin)")"

./scripts/replace-template-placeholders.sh "$REPO_NAME" "$LIB_NAME"

# GitHub Packages needs a token even for public packages. If the one in ~/.npmrc
# is missing or stale, try the gh login. It is passed by environment variable and
# never written to disk.
install_library() {
  npm install "@oliverlorenz/${LIB_NAME}" && return 0
  local npmrc status=0
  npmrc="$(mktemp)"
  echo '//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}' > "$npmrc"
  NODE_AUTH_TOKEN="${NODE_AUTH_TOKEN:-$(gh auth token)}" NPM_CONFIG_USERCONFIG="$npmrc" \
    npm install "@oliverlorenz/${LIB_NAME}" || status=$?
  rm -f "$npmrc"
  return "$status"
}

if ! install_library; then
  echo "Error: could not install @oliverlorenz/${LIB_NAME}. Log in with a token that has" >&2
  echo "read:packages (gh auth refresh -s read:packages), then run: npm install @oliverlorenz/${LIB_NAME}" >&2
  exit 1
fi

# Not imported yet; the implementation removes this exception.
node -e '
const fs = require("fs");
const config = JSON.parse(fs.readFileSync("knip.json"));
config.ignoreDependencies = [`@oliverlorenz/${process.argv[1]}`];
fs.writeFileSync("knip.json", JSON.stringify(config, null, 2) + "\n");
' "$LIB_NAME"

git add -A
git commit -m "chore: bootstrap repo from .lib-server-template

Sets up ${REPO_NAME} for @oliverlorenz/${LIB_NAME} and removes template-only
scaffolding."

echo "Done. Next: push, run scripts/setup-ruleset.sh, then implement src/service/ (see CLAUDE.md)."
