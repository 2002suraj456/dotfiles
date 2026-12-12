#!/bin/sh
set -eu

usage() {
  printf 'Usage: %s [--dry-run] [--backup] [zsh|tmux|ghostty ...]\n' "$0"
  printf 'With no programs listed, install all three. --backup renames conflicts to .bak.\n'
}

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
dry_run=no
backup=no
while [ "$#" -gt 0 ]; do
  case $1 in
    --dry-run|-n) dry_run=yes ;;
    --backup) backup=yes ;;
    --help|-h) usage; exit 0 ;;
    --) shift; break ;;
    -*) usage >&2; exit 1 ;;
    *) break ;;
  esac
  shift
done
[ "$#" -gt 0 ] || set -- zsh tmux ghostty

: "${HOME:?HOME must be set}"
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
zsh_home=${ZDOTDIR:-$HOME}

select_paths() {
  case $1 in
    zsh) source=$repo/zsh/.zshrc; target=$zsh_home/.zshrc ;;
    tmux) source=$repo/tmux/.tmux.conf; target=$HOME/.tmux.conf ;;
    ghostty) source=$repo/ghostty/.config/ghostty/config.ghostty
             target=$config_home/ghostty/config.ghostty ;;
    *) fail "Unknown program: $1" ;;
  esac
}

already_linked() {
  [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]
}

exists() {
  [ -e "$1" ] || [ -L "$1" ]
}

# Check every requested program before changing any files.
for program do
  select_paths "$program"
  [ -f "$source" ] || fail "Missing repository config: $source"
  case $target in /*) ;; *) fail "Config path must be absolute: $target" ;; esac
  already_linked && continue
  if exists "$target"; then
    if [ -d "$target" ] && [ ! -L "$target" ]; then
      fail "Refusing to replace a directory: $target"
    fi
    [ "$backup" = yes ] || fail "Already exists: $target (use --backup to keep a copy)"
    if exists "$target.bak"; then fail "Backup already exists: $target.bak"; fi
  fi
done

for program do
  select_paths "$program"
  if already_linked; then
    printf 'Already linked: %s\n' "$target"
    continue
  fi
  if exists "$target"; then
    printf 'Backup: %s -> %s\n' "$target" "$target.bak"
    if [ "$dry_run" = no ]; then mv "$target" "$target.bak"; fi
  fi
  printf 'Link:   %s -> %s\n' "$target" "$source"
  if [ "$dry_run" = no ]; then
    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
  fi
done
