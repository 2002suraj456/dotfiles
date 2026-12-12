# Dotfiles

Run the installer from this checkout on Linux or macOS. It does not require GNU Stow.

```sh
./install.sh --dry-run --backup  # preview links and backups
./install.sh --backup            # install all three, preserving existing configs
./install.sh tmux                # install just tmux; refuse to replace an existing config
```

| Program | Repository file | Symlink location |
| --- | --- | --- |
| Zsh | `zsh/.zshrc` | `${ZDOTDIR:-$HOME}/.zshrc` |
| tmux | `tmux/.tmux.conf` | `~/.tmux.conf` |
| Ghostty | `ghostty/.config/ghostty/config.ghostty` | `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config.ghostty` |

`--backup` moves a conflicting file or symlink to `<path>.bak` without overwriting an existing backup. Running the installer again leaves its existing links alone. Keep this checkout in place so the links stay valid. On macOS, Ghostty can also load a config from `~/Library/Application Support/com.mitchellh.ghostty/`; check there if settings are overridden.

The installer only links configs. It does not install optional tools or local helpers such as fzf-tab, Fofo, or the tmux scripts in `~/.local/scripts/`. The tmux pinned-session list (`~/.config/tmux/session-order`) stays local. The existing Linux/X11 `picom` and `hotkey.d` Stow packages are unchanged and are not installed by this script.
