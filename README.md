# Workspace Deck Installer

Public bootstrap for the private Workspace Deck team distribution.

## Install

Create a Fine-grained GitHub personal access token with access to only
`workspace-deck/workspace-deck` and repository permission `Contents: Read-only`.
Then run:

```bash
bash <(curl -fsSL \
  https://raw.githubusercontent.com/workspace-deck/workspace-deck-installer/main/install.sh)
```

The bootstrap asks for the token without echoing it, stores it at
`~/.config/workspace-deck/github-token` with mode `0600`, verifies private
repository access, and runs the release-aware installer. GitHub CLI and browser
login are not required.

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
