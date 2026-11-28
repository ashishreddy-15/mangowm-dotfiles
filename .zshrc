# ~/.zshrc: interactive zsh for MangoWM (plain zsh, no framework, fast startup)
# Plugins come from Arch packages: zsh-autosuggestions, zsh-syntax-highlighting,
# zsh-history-substring-search, zsh-completions, fzf, eza, bat, fd, pkgfile.
# Colours: Neutral Gray, terminal variant (muted hues, same as foot.ini and nvim).

# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
typeset -U path PATH                      # no duplicate PATH entries
path=(~/.local/bin $path)

export EDITOR=micro VISUAL=micro          # simple editor with Ctrl+S / Ctrl+Q
export PAGER=less LESS='-R -i'            # colours, case-insensitive search
export BAT_THEME=ansi                     # bat follows the terminal palette
export MANPAGER="sh -c 'col -bx | bat -l man -p'"   # coloured man pages
export MANROFFOPT='-c'

[[ -d ~/.cache/zsh ]] || mkdir -p ~/.cache/zsh

# Java and Maven from SDKMAN (~/.sdkman), without SDKMAN's own shell setup, which
# sources a large script in every new shell. Instead each tool's `current` version
# goes on PATH and JAVA_HOME / MAVEN_HOME point at it (nothing is run), and `sdk`
# loads SDKMAN the first time you type it. `sdk default java <version>` moves
# `current`, so new shells follow it. Neovim's intellij-lsp uses the same JDK.
export SDKMAN_DIR=~/.sdkman
if [[ -d $SDKMAN_DIR/candidates ]]; then
    path=($SDKMAN_DIR/candidates/*/current/bin(N) $path)
    [[ -d $SDKMAN_DIR/candidates/java/current ]]  && export JAVA_HOME=$SDKMAN_DIR/candidates/java/current
    [[ -d $SDKMAN_DIR/candidates/maven/current ]] && export MAVEN_HOME=$SDKMAN_DIR/candidates/maven/current
fi
sdk() {
    unfunction sdk
    source "$SDKMAN_DIR/bin/sdkman-init.sh" && sdk "$@"
}

# ---------------------------------------------------------------------------
# History: large, shared between open terminals, no duplicates
# ---------------------------------------------------------------------------
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY       # save timestamps
setopt SHARE_HISTORY          # every terminal sees new commands immediately
setopt HIST_IGNORE_ALL_DUPS   # keep only the latest copy of a command
setopt HIST_IGNORE_SPACE      # " secret-command" (leading space) is not saved
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY            # !! and friends expand first, run on second Enter

# ---------------------------------------------------------------------------
# Behaviour
# ---------------------------------------------------------------------------
setopt AUTO_CD                # type a folder name to cd into it
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT   # `cd -<Tab>` lists recent dirs
setopt INTERACTIVE_COMMENTS   # allow # comments at the prompt
setopt NO_BEEP
setopt NO_FLOW_CONTROL        # Ctrl+S / Ctrl+Q don't freeze the terminal
WORDCHARS=${WORDCHARS//[\/.\-_]/}   # Ctrl+Backspace/arrows stop at / . - _

# ---------------------------------------------------------------------------
# Completion: Tab opens a menu you can move through with the arrow keys
# ---------------------------------------------------------------------------
eval "$(dircolors -b)"
autoload -Uz compinit
compinit -d ~/.cache/zsh/zcompdump
zmodload zsh/complist

setopt COMPLETE_IN_WORD ALWAYS_TO_END
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#6f6f6f}%d%f'
zstyle ':completion:*:warnings' format '%F{#6f6f6f}no matches%f'
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.cache/zsh

# ---------------------------------------------------------------------------
# Keys: desktop-style editing (Ctrl+arrows by word, Home/End, Ctrl+Backspace)
# ---------------------------------------------------------------------------
bindkey -e
typeset -gA key
key[Home]=${terminfo[khome]}   key[End]=${terminfo[kend]}
key[Delete]=${terminfo[kdch1]} key[ShiftTab]=${terminfo[kcbt]}
key[Up]=${terminfo[kcuu1]}     key[Down]=${terminfo[kcud1]}
[[ -n ${key[Home]}   ]] && bindkey -- ${key[Home]}   beginning-of-line
[[ -n ${key[End]}    ]] && bindkey -- ${key[End]}    end-of-line
[[ -n ${key[Delete]} ]] && bindkey -- ${key[Delete]} delete-char
[[ -n ${key[ShiftTab]} ]] && bindkey -M menuselect -- ${key[ShiftTab]} reverse-menu-complete
bindkey '^[[1;5D' backward-word         # Ctrl+Left
bindkey '^[[1;5C' forward-word          # Ctrl+Right
bindkey '^H'      backward-kill-word    # Ctrl+Backspace
bindkey '^[[3;5~' kill-word             # Ctrl+Delete
bindkey '^Z'      undo                  # Ctrl+Z undoes the last edit

# terminfo key codes are only valid in "application mode"
if (( ${+terminfo[smkx]} && ${+terminfo[rmkx]} )); then
    autoload -Uz add-zle-hook-widget
    zle_application_mode_start() { echoti smkx }
    zle_application_mode_stop()  { echoti rmkx }
    add-zle-hook-widget -Uz zle-line-init   zle_application_mode_start
    add-zle-hook-widget -Uz zle-line-finish zle_application_mode_stop
fi

# ---------------------------------------------------------------------------
# fzf: Ctrl+R search history, Ctrl+T insert a file path, Alt+C jump to a folder
# ---------------------------------------------------------------------------
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
export FZF_DEFAULT_OPTS="--height 40% --layout reverse --border rounded --info inline-right
  --color bg:-1,bg+:#2e2e2e,fg:#a8a8a8,fg+:#f0f0f0,hl:#ffffff,hl+:#ffffff
  --color border:#333333,prompt:#c6c6c6,pointer:#c6c6c6,marker:#c6c6c6
  --color info:#6f6f6f,spinner:#6f6f6f,header:#6f6f6f,gutter:-1"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons=always --color=always {}'"
source /usr/share/fzf/key-bindings.zsh
source /usr/share/fzf/completion.zsh

# ---------------------------------------------------------------------------
# Plugins
# ---------------------------------------------------------------------------
# Grey "ghost" suggestion from history; → or End accepts it, Ctrl+→ one word
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6f6f6f'
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=200
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Unknown command? Suggest the package that provides it. Needs the package
# database once: `sudo pkgfile -u` (pkgfile-update.timer keeps it fresh after).
if [[ -r /usr/share/doc/pkgfile/command-not-found.zsh && -n /var/cache/pkgfile/*.files(#qN) ]]; then
    source /usr/share/doc/pkgfile/command-not-found.zsh
fi

# Syntax highlighting: green = command exists, red = it doesn't (as you type)
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#cb8c7f'
ZSH_HIGHLIGHT_STYLES[command]='fg=#89a46a'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#89a46a'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#89a46a'
ZSH_HIGHLIGHT_STYLES[function]='fg=#89a46a'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#89a46a,underline'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#c6c6c6'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#8d8d8d'
ZSH_HIGHLIGHT_STYLES[path]='fg=#c8c8c8,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#c6c6c6'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#a8a8a8'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#a8a8a8'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#b79665'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#b79665'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#b79665'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#6f6f6f'

# Up/Down search history for what you've typed so far (after syntax highlighting)
source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=#2e2e2e,fg=#f0f0f0'
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND='fg=#cb8c7f'
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
[[ -n ${key[Up]}   ]] && bindkey -- ${key[Up]}   history-substring-search-up
[[ -n ${key[Down]} ]] && bindkey -- ${key[Down]} history-substring-search-down
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# ---------------------------------------------------------------------------
# Aliases
# ---------------------------------------------------------------------------
alias ls='eza --group-directories-first --icons=auto'
alias ll='eza -l --group-directories-first --icons=auto --git --time-style=relative'
alias la='ll -a'
alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
alias cat='bat --paging=never --style=plain'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias mkdir='mkdir -p'
alias ..='cd ..'
alias ...='cd ../..'
alias help='tldr'                 # short examples: `help tar`

# Packages (kept from the old dotfiles)
alias pin='sudo pacman -S --needed'   # install
alias pss='sudo pacman -Ss'           # search
alias prm='sudo pacman -Rns'          # remove with unused deps
alias pup='sudo pacman -Syy'          # refresh package lists only
alias pug='sudo pacman -Syyu'         # full system upgrade

alias gs='git status'
alias reload='source ~/.zshrc'

# ---------------------------------------------------------------------------
# Foot terminal integration
# ---------------------------------------------------------------------------
autoload -Uz add-zsh-hook

# Report the current folder (OSC 7): Ctrl+Shift+N opens a new terminal here
_osc7_pwd() {
    (( ZSH_SUBSHELL )) && return
    emulate -L zsh
    setopt extendedglob
    local LC_ALL=C
    printf '\e]7;file://%s%s\e\\' $HOST ${PWD//(#m)([^@-Za-z&-;_~])/%${(l:2::0:)$(([##16]#MATCH))}}
}
add-zsh-hook chpwd _osc7_pwd
_osc7_pwd

# Mark each prompt (OSC 133): Ctrl+Shift+Z / X jumps between previous commands
_osc133_prompt() { print -Pn '\e]133;A\e\\' }

# Window title: folder while idle, command while running
_title_idle() { print -Pn '\e]2;%~\a' }
_title_cmd()  { print -n "\e]2;${(q)1[1,60]}\a" }
add-zsh-hook preexec _title_cmd

# ---------------------------------------------------------------------------
# Prompt (two lines, calm):
#   ~/mangowm  main*  took 12s
#   ❯                        (red ❯ when the last command failed)
# ---------------------------------------------------------------------------
autoload -Uz vcs_info
setopt PROMPT_SUBST
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats       '  %F{#8d8d8d}%b%f%F{#b79665}%u%c%f'
zstyle ':vcs_info:git:*' actionformats '  %F{#8d8d8d}%b%f %F{#b79665}%a%u%c%f'

zmodload zsh/datetime
_cmd_start=0
_prompt_took=''
_prompt_first=1
_timer_start() { _cmd_start=$EPOCHREALTIME }
_prompt_precmd() {
    vcs_info
    _prompt_took=''
    if (( _cmd_start > 0 )); then
        local secs=$(( EPOCHREALTIME - _cmd_start ))
        if (( secs >= 3 )); then
            local s=${secs%.*}
            if (( s >= 60 )); then _prompt_took="  %F{#6f6f6f}took $(( s / 60 ))m $(( s % 60 ))s%f"
            else _prompt_took="  %F{#6f6f6f}took ${s}s%f"; fi
        fi
        _cmd_start=0
    fi
    # Blank line between commands, but not above the very first prompt
    (( _prompt_first )) && _prompt_first=0 || print
    _osc133_prompt
    _title_idle
}
add-zsh-hook preexec _timer_start
add-zsh-hook precmd _prompt_precmd

# Long paths keep the last three folders: …/src/main/java
PROMPT='%B%F{#f0f0f0}%(4~|…/%3~|%~)%f%b${vcs_info_msg_0_}${_prompt_took}
%(?.%F{#c6c6c6}.%F{#cb8c7f})❯%f '

# `clear` shouldn't leave a blank line above the next prompt
alias clear='_prompt_first=1; command clear'
