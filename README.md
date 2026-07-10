# Workspace Deck Installer

Public bootstrap for the private Workspace Deck team distribution.

## Install

```bash
bash <(curl -fsSL \
  https://raw.githubusercontent.com/workspace-deck/workspace-deck-installer/main/install.sh)
```

The bootstrap:

1. Installs GitHub CLI when it is missing.
2. Opens GitHub browser authentication.
3. Verifies access to `workspace-deck/workspace-deck`.
4. Runs the private, release-aware installer.

The GitHub account must have read access to the private Workspace Deck
repository. This public repository contains no application source, release
binary, token, or credential.

Fresh installs ask for an HTTP port and default to `8420`. After installation,
the management command supports:

```bash
workspace-deck status
workspace-deck stop
workspace-deck restart
workspace-deck update
workspace-deck uninstall
```

If `workspace-deck` is not found in the current shell, open a new terminal or
run:

```bash
export PATH="$HOME/.local/bin:$PATH"
```
