# Ctrl+Right -> move forward one word (^[[1;5C is the terminal escape code)
bindkey '^[[1;5C' forward-word

# Ctrl+Left -> move backward one word (^[[1;5D is the terminal escape code)
bindkey '^[[1;5D' backward-word

# Ctrl+F -> fzf file picker (no hidden files)
bindkey '^F' _fzf_file_no_hidden

# Edit commands with editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^e' edit-command-line

# Magic space
bindkey ' ' magic-space
