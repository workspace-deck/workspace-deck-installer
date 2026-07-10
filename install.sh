#!/usr/bin/env bash
# Public bootstrap for the private Workspace Deck distribution.
set -euo pipefail

REPO="${WORKSPACE_DECK_GITHUB_REPO:-workspace-deck/workspace-deck}"

as_root() {
  if [[ "$(id -u)" == 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    echo "Administrator access is required to install GitHub CLI." >&2
    exit 1
  fi
}

install_gh() {
  if command -v gh >/dev/null 2>&1; then
    return
  fi

  echo "GitHub CLI is not installed; installing it now."
  if command -v apt-get >/dev/null 2>&1; then
    as_root apt-get update
    as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y gh ca-certificates curl
  elif command -v dnf >/dev/null 2>&1; then
    as_root dnf install -y gh ca-certificates curl
  elif command -v brew >/dev/null 2>&1; then
    brew install gh
  else
    echo "Cannot install GitHub CLI automatically on this system." >&2
    echo "Install gh from https://cli.github.com/ and rerun this command." >&2
    exit 1
  fi
}

install_gh

if ! gh auth status --hostname github.com >/dev/null 2>&1; then
  echo "Opening GitHub browser authentication."
  gh auth login --hostname github.com --git-protocol https --web
fi

if ! gh repo view "${REPO}" >/dev/null 2>&1; then
  account="$(gh api user --jq .login 2>/dev/null || echo unknown)"
  echo "GitHub account '${account}' cannot read the private repository ${REPO}." >&2
  echo "Ask a repository owner to grant this account read access, then rerun." >&2
  exit 1
fi

echo "GitHub access verified. Starting the private installer."
bash <(
  gh api -H "Accept: application/vnd.github.raw+json" \
    "repos/${REPO}/contents/install.sh"
) "$@"
