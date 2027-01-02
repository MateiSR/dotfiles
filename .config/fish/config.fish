set -gx LANG en_US.UTF-8
set -gx EDITOR /usr/bin/nvim
set -gx MANPAGER 'nvim +Man!'
set -gx BAT_THEME ansi
set -gx FZF_DEFAULT_OPTS '--color=base16,bg+:0,gutter:0,pointer:111,marker:111,hl:111,hl+:111'
# Gray permissions, sizes, owners and dates, so that the names stand out.
set -gx EZA_COLORS (string join : {ur,uw,ux,ue,gr,gw,gx,tr,tw,tx,su,sf,xa,sn,sb,uu,un,gu,gn,da,lp}=90)
fish_add_path --path --move ~/.local/bin ~/.bun/bin
set -g fish_greeting
set -g fish_key_bindings fish_vi_key_bindings

alias c='bat'
alias vv="~/.config/dotfiles/scripts/vv.sh"

alias gc='git commit -m'
alias gca='git commit -a -m'
alias gp='git push origin HEAD'
alias gpu='git pull origin'
alias gst='git status'
alias glog="git log --graph --topo-order --pretty='%w(100,0,6)%C(yellow)%h%C(brightblack)%d %C(cyan)%ar %C(green)%an%n%C(bold)%C(white)%s %N' --abbrev-commit"
alias gdiff='git diff'
alias gco='git checkout'
alias gb='git branch'
alias gba='git branch -a'
alias gadd='git add'
alias ga='git add -p'
alias gcoall='git checkout -- .'
alias gr='git remote'
alias gre='git reset'

alias lg='lazygit'

alias dco='docker compose'
alias dps='docker ps'
alias dpa='docker ps -a'
alias dl='docker ps -l -q'
alias dx='docker exec -it'
alias dka="docker kill (docker ps -q)"

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'

alias v='/usr/bin/nvim'

alias nm='nmap -sC -sV -oN nmap'

alias cl='clear'

alias http='xh'

alias l='eza -l --icons --git -a'
alias la='eza --tree --level=2 --long --icons --git'

function cx
    cd $argv; and la
end
function fcd
    set -l dir (fd --type d | fzf); and cd $dir; and la
end
function f
    set -l file (fd --type f | fzf); and wl-copy $file
end
function fv
    set -l file (fd --type f | fzf); and nvim $file
end

if status is-interactive
    set -gx GPG_TTY (tty)
    starship init fish | source
    zoxide init fish | source
    fzf --fish | source
    alias cd='z'
end
