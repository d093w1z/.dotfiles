# ~/.bashrc — fallback shell (login shell is zsh); mirrors the zsh setup
[[ $- != *i* ]] && return

# history: shared across terminals, large, no dups / space-prefixed lines
HISTCONTROL=ignoreboth:erasedups
HISTSIZE=50000
HISTFILESIZE=50000
shopt -s histappend checkwinsize globstar autocd
PROMPT_COMMAND='history -a'

# PATH (same as zsh), without duplicates on nested shells
for d in "$HOME/.local/bin" "$HOME/bin"; do
    [[ ":$PATH:" == *":$d:"* ]] || PATH="$PATH:$d"
done
export EDITOR=nvim

# prompt: exit code (if non-zero), user:dir [git branch*] $   — same shape as zsh
if [[ -f /usr/share/git/completion/git-prompt.sh ]]; then
    . /usr/share/git/completion/git-prompt.sh
    GIT_PS1_SHOWDIRTYSTATE=1
    GIT_PS1_SHOWUNTRACKEDFILES=1
fi
__prompt() {
    local s=$?
    PS1=''
    ((s)) && PS1+="\[\e[31m\]$s\[\e[0m\] "
    PS1+="\[\e[34m\]\u:\W\[\e[0m\]"
    declare -F __git_ps1 >/dev/null && PS1+="$(__git_ps1 ' [\[\e[33m\]%s\[\e[0m\]]')"
    PS1+=' \$ '
    PS1="\[\e]0;\u@\h: \w\a\]$PS1"   # terminal title
}
PROMPT_COMMAND="__prompt; $PROMPT_COMMAND"

# colors & aliases (same as zsh)
eval "$(dircolors -b ~/.dircolors 2>/dev/null || dircolors -b)"
export LS_COLORS="$LS_COLORS:ow=30;44:"
alias ls='ls --color=auto'
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias v='nvim'

# colored man pages
export LESS_TERMCAP_md=$'\e[1;36m' LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m' LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;32m' LESS_TERMCAP_ue=$'\e[0m'

[[ -f /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion
