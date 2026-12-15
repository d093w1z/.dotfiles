# ~/.zshrc - optimized, faster, clean

###############################################
# BASIC OPTIONS
###############################################
setopt autocd correct interactivecomments magicequalsubst
setopt nonomatch notify numericglobsort promptsubst
setopt auto_pushd pushd_ignore_dups pushd_silent   # `cd -<TAB>` lists recent dirs
WORDCHARS=${WORDCHARS//\/}
PROMPT_EOL_MARK=""

###############################################
# HISTORY
###############################################
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt hist_expire_dups_first hist_ignore_dups hist_ignore_space hist_verify share_history hist_reduce_blanks

alias history="history 0"

###############################################
# KEYBINDINGS
###############################################
bindkey -e
bindkey '^U' backward-kill-line
bindkey '^[[3;5~' kill-word
bindkey '^[[3~' delete-char
bindkey '^H' backward-kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[5~' beginning-of-buffer-or-history
bindkey '^[[6~' end-of-buffer-or-history
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[Z' undo

# DO NOT override space widget; autosuggestions need it
# bindkey ' ' magic-space  # disabled

###############################################
# COMPLETION
###############################################
zstyle ':completion:*' menu select
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' rehash true
zstyle ':completion:*' verbose true

###############################################
# GIT PROMPT FUNCTIONS
###############################################
parse_git_branch() {
  local st branch color=green
  # one git call: first line "## branch...upstream", the rest are changes
  st=$(git status --porcelain -b 2>/dev/null) || return
  branch=${${${st%%$'\n'*}#\#\# }%%...*}
  branch=${branch#No commits yet on }
  [[ $st == *$'\n'* ]] && color=yellow

  echo "[%F{$color}${branch}%F{reset}]"
}

update_prompt() {
  # last exit code in red when non-zero
  PS1="%(?..%F{red}%?%f )%F{%(#.red.blue)}%n:%1~%F{reset} $(virtualenv_info)$(parse_git_branch) %(!.#.$) "
}

###############################################
# PYTHON VIRTUAL ENV PROMPT FUNCTIONS
###############################################
virtualenv_info() {
  [[ -n "$VIRTUAL_ENV" ]] && echo "(🐍 $(basename "$VIRTUAL_ENV")) "
}
###############################################
# PROMPT CONFIG
###############################################
PROMPT_ALTERNATIVE=gitprompt
NEWLINE_BEFORE_PROMPT=no

configure_prompt() {
  case "$PROMPT_ALTERNATIVE" in
    twoline)
      PROMPT=$'%F{%(#.blue.green)}┌──(%n㉿%m)-[%F{reset}%~%F{%(#.blue.green)}]\n└─%B%(#.%F{red}#.%F{blue}$)%F{reset}%b '
      RPROMPT=$'%(?.. %? %F{red}%B⨯%b%F{reset})%(1j. %j %F{yellow}%B⚙%b%F{reset}.)'
      ;;
    oneline)
	PROMPT='%n:%~$(parse_git_branch) %(!.#.$) '
	RPROMPT='$(virtualenv_info)'
      ;;
    gitprompt)
      update_prompt
      ;;
  esac
}

precmd_functions+=(configure_prompt)

###############################################
# PROMPT TOGGLING
###############################################
toggle_oneline_prompt() {
  case "$PROMPT_ALTERNATIVE" in
    oneline) PROMPT_ALTERNATIVE=twoline ;;
    twoline) PROMPT_ALTERNATIVE=gitprompt ;;
    *) PROMPT_ALTERNATIVE=oneline ;;
  esac
  configure_prompt
  zle reset-prompt
}
zle -N toggle_oneline_prompt
bindkey '^X^P' toggle_oneline_prompt   # ctrl+x ctrl+p; plain ctrl+p stays "previous command"

###############################################
# TERMINAL TITLE
###############################################
case "$TERM" in
  xterm*|rxvt*|gnome*|alacritty)
    TERM_TITLE=$'\e]0;%n@%m: %~\a'
    ;;
esac

precmd() {
  print -Pnr -- "$TERM_TITLE"
}

# while a command runs, the title shows it (useful in rofi's window switcher)
preexec() {
  [[ -n $TERM_TITLE ]] && print -nr -- $'\e]0;'"${1[1,60]}"$'\a'
}

###############################################
# COLORS & ALIASES
###############################################
if command -v dircolors >/dev/null; then
    eval "$(dircolors -b ~/.dircolors 2>/dev/null || dircolors -b)"
    export LS_COLORS="$LS_COLORS:ow=30;44:"
fi

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'
alias v='nvim'
alias rmf='rm -rf'

###############################################
# PATH
###############################################
typeset -U path   # no duplicates in nested shells
path+=($HOME/.local/bin $HOME/bin)

###############################################
# FASTFETCH
###############################################
# only in a fresh terminal: not in nested shells or the VS Code terminal
if [[ -z $FASTFETCH_SHOWN && $TERM_PROGRAM != vscode ]]; then
  export FASTFETCH_SHOWN=1
  fastfetch
fi

###############################################
# PLUGINS (LOAD ORDER IS CRUCIAL)
###############################################

# 1) Autosuggestions — BEFORE syntax highlighting
if [ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh ]; then
    . /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh
    ZSH_AUTOSUGGEST_STRATEGY=history
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#888'
fi

# 1) Autocomplete — BEFORE syntax highlighting
if [ -f /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh ]; then
    . /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh   # runs compinit itself
else
    autoload -Uz compinit && compinit -d ~/.cache/zcompdump
fi


claude-ghost() (
  set -e
  local tmp_dir
  tmp_dir=$(mktemp -d /tmp/claude-ghost.XXXXXX)
  trap 'rm -rf "$tmp_dir"' EXIT INT TERM

  # Copy existing OAuth credentials if present (skip if using ANTHROPIC_API_KEY)
  if [ -f "$HOME/.claude/.credentials.json" ]; then
    cp "$HOME/.claude/.credentials.json" "$tmp_dir/.credentials.json"
    chmod 600 "$tmp_dir/.credentials.json"
  fi

  # Run from an empty directory so Claude doesn't auto-scan your current repo
  # Remove the next line if you DO want it to read files in your current folder
  cd "$tmp_dir"

  CLAUDE_CONFIG_DIR="$tmp_dir" \
  CLAUDE_CODE_DISABLE_AUTO_MEMORY=1 \
  CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 \
  claude \
    --setting-sources "" \
    --strict-mcp-config \
    --no-chrome \
    "$@"
)

# 2) Syntax highlighting — MUST BE LAST
if [ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh ]; then
    . /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh
fi
