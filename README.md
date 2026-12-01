# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). macOS (Apple Silicon).

## New machine

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply vmsilvamolina
```

That single command:

1. Installs Homebrew (if missing) and everything in `dot_Brewfile`.
2. Writes the dotfiles (zsh, Powerlevel10k, tmux, kitty, eza, Neovim/LazyVim, k9s).
3. Clones Oh My Zsh and TPM (`.chezmoiexternal.toml`) and installs the tmux plugins.

Neovim plugins install themselves on first launch (LazyVim).

## Not managed here

- GPG keys (needed for signed commits) and secrets in the macOS Keychain
  (`AZURE_SUBSCRIPTION_ID`, `TOGGL_API_TOKEN`, `TOGGL_WORKSPACE_ID`).
