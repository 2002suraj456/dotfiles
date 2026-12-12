# Load NVM so its default Node.js and npm are on PATH, as in Bash.
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  source "$NVM_DIR/nvm.sh"
fi

# Warm, Claude Code–inspired prompt using only built-in Zsh modules.
autoload -Uz add-zsh-hook vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats 'git:%b'
zstyle ':vcs_info:git:*' actionformats 'git:%b (%a)'

_warm_prompt_precmd() {
  vcs_info
  psvar[9]=${vcs_info_msg_0_}
}
add-zsh-hook precmd _warm_prompt_precmd

setopt prompt_percent
PROMPT='%K{#3d2b25}%F{#ffc5aa}%B  ZSH  %b%f%k  %F{#ede4dc}%45<…<%~%<<%f%9(V.  %F{#b9a4cc}%9v%f.)'
PROMPT+=$'\n''%(?.%F{#e89473}.%F{#ff807a}[%?] )%(!.#.❯)%f '
RPROMPT='%F{#a99b94}%D{%H:%M}%f'
PROMPT2='%F{#a99b94}…%f '

# Use fzf to filter Zsh's native completion candidates with Tab.
if ! (( $+commands[fzf] )) && [[ -x $HOME/.fzf/bin/fzf ]]; then
  path=("$HOME/.fzf/bin" $path)
fi
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':fzf-tab:*' fzf-flags '--color=fg:#ede4dc,bg:#1d1a19,fg+:#fff2e9,bg+:#3d2b25,hl:#e89473,hl+:#ffc5aa,pointer:#e89473'
autoload -Uz compinit
compinit
if (( $+commands[fzf] )) && [[ -r $HOME/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
  source "$HOME/.local/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh"
fi

# Run fofo outside ZLE so tmux gets normal terminal input and job control.
# Save the current command line for when fofo exits or tmux detaches.
_fofo_widget() {
  zle .push-input
  BUFFER='"$HOME/personal/fofo/fofo"'
  zle .accept-line
}
zle -N _fofo_widget
bindkey '^F' _fofo_widget

# Fuzzy-jump to a directory, or to the parent of a selected file.
cds() {
  local target
  target=$(
    python3 -c '
import os, signal, sys
from collections import deque
signal.signal(signal.SIGPIPE, signal.SIG_DFL)
q = deque(["."])
while q:
    d = q.popleft()
    try:
        with os.scandir(d) as entries:
            for entry in entries:
                if entry.is_dir(follow_symlinks=False):
                    print(entry.path)
                    q.append(entry.path)
                elif entry.is_file(follow_symlinks=False):
                    print(entry.path)
        sys.stdout.flush()
    except OSError:
        pass
' 2>/dev/null | fzf --height 40% --reverse
  ) || return

  if [[ -d $target ]]; then
    cd -- "$target"
  elif [[ -f $target ]]; then
    cd -- "${target:h}"
  fi
}
