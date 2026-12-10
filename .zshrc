typeset -U path fpath

DEFAULT_USER="mark"
EMAIL="mark.sims@bluepie.co.uk"
export GOPATH=$HOME/dev/go
path=(
  /opt/homebrew/bin
  /opt/homebrew/sbin
  /usr/local/bin
  /usr/local/sbin
  /usr/bin
  /bin
  /usr/sbin
  /sbin
  /opt/X11/bin
  $HOME/.local/bin
  $GOPATH/bin
  $path
)

# Machine-specific PATH entries, only if they exist
[[ -d "$HOME/dev/mm/mmgaws" ]] && path=("$HOME/dev/mm/mmgaws" $path)
[[ -d "$HOME/.npm-global/bin" ]] && path=("$HOME/.npm-global/bin" $path)

# set PATH so it includes user's private bin if it exists
[[ -d "$HOME/bin" ]] && path=("$HOME/bin" $path)

# Cache dir used by the oh-my-zsh plugins/libs loaded via antidote
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh"
[[ -d "$ZSH_CACHE_DIR/completions" ]] || mkdir -p "$ZSH_CACHE_DIR/completions"
fpath=("$ZSH_CACHE_DIR/completions" $fpath)

# Correction (oh-my-zsh ENABLE_CORRECTION behaviour)
setopt correct_all


# Plugins (see ~/.zsh_plugins.txt)
source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh
antidote load

# Node version manager
eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

alias vi="nvim"
alias vim="nvim"
# alias vi="vim"

export EDITOR=nvim
export VISUAL=nvim

# PROMPT='%{%f%b%k%}$(build_prompt)
# $(prompt_segment white white "")$(prompt_end) '

# History
HISTSIZE=100000
SAVEHIST=100000
[[ -n "$HISTFILE" ]] || HISTFILE="$HOME/.zsh_history"
setopt share_history
setopt hist_ignore_dups
setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_space
setopt hist_verify
# umask 027
alias gs='git status'
alias gc='git commit'
alias trim="ex +'bufdo!%s/\s\+$//e' -scxa"
alias retab="ex +'set ts=2' +'bufdo retab' -scxa"

# Vi mode and history search on up/down arrows
bindkey -v
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey -M viins "^[[A" up-line-or-beginning-search # Up
bindkey -M viins "^[[B" down-line-or-beginning-search # Down
bindkey -M vicmd "^[[A" up-line-or-beginning-search
bindkey -M vicmd "^[[B" down-line-or-beginning-search

export GPG_TTY=$(tty)
[[ -x /opt/homebrew/bin/python3 ]] && alias python=/opt/homebrew/bin/python3
# Corporate CA (enabled only where the file exists)
[[ -f "$HOME/dev/trendy/netskope-CA.pem" ]] && export NODE_EXTRA_CA_CERTS=~/dev/trendy/netskope-CA.pem

# pnpm (only if installed)
if [[ -d "$HOME/.pnpm" ]]; then
  export PNPM_HOME="$HOME/.pnpm"
  path=("$PNPM_HOME" $path)
fi

# rbenv (only if installed)
if [[ -d "$HOME/.rbenv" ]] && (( $+commands[rbenv] )); then
  eval "$(rbenv init - zsh)"
fi

# wizcli completion (only if installed)
if (( $+commands[wizcli] )); then
  autoload -U +X bashcompinit && bashcompinit
  complete -o nospace -C wizcli wizcli
fi

# Starship: cached init script, regenerated when the starship binary is newer
() {
  local cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/starship-init.zsh
  local bin=/opt/homebrew/bin/starship
  [[ -x $bin ]] || bin=${commands[starship]}
  if [[ ! -s $cache || $bin -nt $cache ]]; then
    mkdir -p $cache:h
    "$bin" init zsh >| $cache.tmp.$$ && mv -f $cache.tmp.$$ $cache
  fi
  source $cache
}

# compinit: full run (with security check) at most once a day, otherwise compinit -C
run-compinit() {
  emulate -L zsh
  setopt local_options extended_glob
  local zcompdump=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump
  [[ -d $zcompdump:h ]] || mkdir -p $zcompdump:h
  if [[ $1 == (-f|--force) ]]; then
    shift
    [[ -r $zcompdump ]] && rm -f -- $zcompdump
  fi
  if [[ -n $zcompdump(#qNmh-24) ]]; then
    compinit -C -d $zcompdump
  else
    compinit -d $zcompdump
    touch $zcompdump
  fi
}
