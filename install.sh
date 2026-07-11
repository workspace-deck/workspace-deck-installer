#!/usr/bin/env bash
# Public bootstrap for the private Workspace Deck distribution.
set -euo pipefail

REPO="${WORKSPACE_DECK_GITHUB_REPO:-workspace-deck/workspace-deck}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/workspace-deck"
TOKEN_FILE="${WORKSPACE_DECK_GITHUB_TOKEN_FILE:-${CONFIG_DIR}/github-token}"
TOKEN="${WORKSPACE_DECK_GITHUB_TOKEN:-}"
INSTALLER_TMP="${CONFIG_DIR}/install.sh.tmp"

cleanup() {
  rm -f "${INSTALLER_TMP}"
}
trap cleanup EXIT

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required. On Ubuntu/WSL run: sudo apt-get install -y curl ca-certificates" >&2
  exit 1
fi

mkdir -p "${CONFIG_DIR}"
if [[ -z "${TOKEN}" && -s "${TOKEN_FILE}" ]]; then
  TOKEN="$(cat "${TOKEN_FILE}")"
fi
if [[ -z "${TOKEN}" ]]; then
  if [[ ! -r /dev/tty ]]; then
    echo "Set WORKSPACE_DECK_GITHUB_TOKEN or run this installer from an interactive terminal." >&2
    exit 1
  fi
  read -r -s -p "GitHub read-only token: " TOKEN </dev/tty
  echo >/dev/tty
fi
if [[ -z "${TOKEN}" ]]; then
  echo "GitHub token cannot be empty." >&2
  exit 1
fi

umask 077
printf '%s\n' "${TOKEN}" >"${TOKEN_FILE}"
chmod 600 "${TOKEN_FILE}"

echo "Checking private repository access."
if ! curl -fsSL \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Accept: application/vnd.github.raw+json" \
  "https://api.github.com/repos/${REPO}/contents/install.sh" \
  -o "${INSTALLER_TMP}"; then
  echo "The token cannot read ${REPO}. Grant Contents: Read-only access and try again." >&2
  exit 1
fi

chmod 700 "${INSTALLER_TMP}"
echo "GitHub access verified. Starting the private installer."
WORKSPACE_DECK_GITHUB_TOKEN="${TOKEN}" \
WORKSPACE_DECK_GITHUB_TOKEN_FILE="${TOKEN_FILE}" \
  bash "${INSTALLER_TMP}" "$@"
