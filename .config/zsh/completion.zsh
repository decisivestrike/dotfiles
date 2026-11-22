autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Fzf key bindings and fuzzy completion
source <(fzf --zsh)

# Bun
[ -s "/home/inqlog/.bun/_bun" ] && source "/home/inqlog/.bun/_bun"

# Zoxide
eval "$(zoxide init zsh)"