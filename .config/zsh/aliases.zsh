# Bat
alias cat='bat -p --theme=kanagawa'

# Eza
alias ls='eza --icons=always'
alias l='eza -lh --icons=always --git'
alias la='eza -ah --icons=always --git'
alias lla='eza -lah --icons=always --git'
alias tree='eza --icons=always --tree'

compdef eza=ls

# Git
alias gaa='git add --all'
alias gst='git status'
alias gc='git commit --verbose'
alias gp='git push'
alias gpr='git pull --rebase'
alias gm='git merge'
alias grb='git rebase'
alias gcp='git cherry-pick'
alias grf='git reflog'
alias gloga='git log --oneline --decorate --graph --all'

alias gsmu='git submodule update --init --recursive'
alias gsms='git submodule status'
alias gsma='git submodule add'

# Herdr
alias hsl='herdr session list'
alias hsa='herdr session attach'
alias hss='herdr session stop'
alias hsd='herdr session delete'

# Ripgrep
alias grep='rg --color=auto'

# Zoxide
alias cd='z'

# Other
alias diff='diff --color=auto'
alias df='df -h'

# Shortcuts
alias ff='fastfetch'
alias hx='helix'
alias matrix="tmatrix --background=default -s 60 --fall-speed=0.1,0.2 --title='D E C I S I V E S T R I K E'"
alias pipes='pipes.sh'
alias bonsai='cbonsai'
alias markitdown="$HOME/code/builds/markitdown/.venv/bin/markitdown"

# Commands
alias update-grub='sudo grub-mkconfig -o /boot/grub/grub.cfg'
alias large-dirs='du -h . --max-depth=1 2>/dev/null | sort -rh | head -10'
alias gpu-temp='nvidia-smi --query-gpu=temperature.gpu --format=noheader'
alias regenerate-booster-images='sudo bash /usr/lib/booster/regenerate_images'