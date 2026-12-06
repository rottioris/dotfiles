# conf.d/aliases.fish

# Navigation
alias ..="cd .."
alias ...="cd ../.."

# Listing
alias ls="eza --icons -a --group-directories-first"
alias ll="eza -lah --icons --git"
alias lt="eza --tree --level=2 --icons"

# Misc
alias cls="clear"

# Editor
alias v="nvim"

# Search (ripgrep)
alias rg="rg --smart-case"

# Pacman
alias syu="doas pacman -Syu"
alias i="doas pacman -S"
alias rns="doas pacman -Rns"

# fish
alias hcls="builtin history clear"

function clean
    pacman -Qtdq | ifne doas pacman -Rns -
    doas paccache -r
end
