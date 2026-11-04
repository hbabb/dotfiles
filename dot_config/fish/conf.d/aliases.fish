# =========================================================
# Personal aliases and functions (fish)
# =========================================================
# chezmoi installs this file as ~/.config/fish/conf.d/aliases.fish.
#
# How this overrides omarchy-fish:
# - omarchy-fish installs its aliases as functions in fish's
#   system-wide "vendor" folders. Fish only loads one of those
#   the first time you run a name that isn't defined yet.
# - Every file in ~/.config/fish/conf.d runs at startup, so the
#   aliases and functions below are already defined by then.
#   When you type `lt`, `ls`, `ga`, etc., fish uses these and
#   never loads the omarchy-fish version.
# - conf.d files run in filename order, and a file here with the
#   same name as a vendor one replaces it. This file is named
#   aliases.fish so it does NOT replace omarchy-fish's init.fish
#   (which sets up mise, zoxide, starship and fzf).
#
# In fish, `alias name 'command'` creates a small function. It also
# passes along the wrapped command's tab completions automatically.

# =========================================================
# File system
# =========================================================
if type -q eza
    # Better ls
    alias ls 'eza -lh --group-directories-first --icons=auto --git'
    alias ll 'eza --icons auto'
    alias lla 'll -a'
    alias lsa 'ls -a'
    # Detailed listing including hidden files
    alias la 'eza -lah --icons=auto --git --group-directories-first'
    alias lt 'eza --tree --level=5 --long --icons --git --group-directories-first -I "node_modules|.venv"'
    alias lta 'lt -a -I ".git|.jj|node_modules|.venv"'
    # Tree view
    alias tree 'eza --tree --icons=auto'

    # Reuse ls completions for eza: the zsh `compdef eza=ls` line
    # isn't needed in fish. eza ships its own fish completions, and
    # each alias above inherits them automatically.
end

# =========================================================
# Core utilities
# =========================================================
if type -q bat
    alias cat bat
else if type -q batcat
    # Debian/Ubuntu name the bat binary "batcat"
    alias cat batcat
end

if type -q rg
    alias grep 'rg --color=auto'
end

# Only add --color if this diff supports it (GNU diff does)
if diff --color=auto /dev/null /dev/null &>/dev/null
    alias diff 'diff --color=auto'
end

# When an alias has the same name as the command it runs, fish
# calls the real command (`command df`), so this doesn't loop.
alias df 'df -h'

# =========================================================
# Navigation
# =========================================================

# Fish doesn't allow a function (or alias) named `-`, so this is an
# abbreviation instead: typing `-` and pressing Enter or Space
# expands it to `cd -`, which jumps to the previous directory.
abbr --add -- - 'cd -'
alias .. 'cd ..'
alias ... 'cd ../..'
alias .... 'cd ../../..'

# =========================================================
# File preview and fuzzy finder
# =========================================================

# The zsh version had to `unalias ff eff` first. That isn't needed
# here: omarchy-fish's ff and eff are functions, and defining these
# functions below simply replaces them.

function ff --description 'Fuzzy find a file with a bat preview'
    if not type -q fzf
        echo "Error: fzf is not installed" >&2
        return 127
    end

    if type -q bat
        fzf --preview 'bat --style=numbers --color=always --line-range :500 {}'
    else if type -q batcat
        fzf --preview 'batcat --style=numbers --color=always --line-range :500 {}'
    else
        fzf
    end
end

function eff --description 'Open a fuzzy-found file in your editor'
    # `set` keeps ff's exit status, so `or return` stops here
    # if fzf was cancelled (Esc / Ctrl-C)
    set -l file (ff); or return
    test -n "$file"; or return

    # Use $EDITOR if it's set, otherwise fall back to nvim
    # (same as zsh's ${EDITOR:-nvim})
    set -l editor $EDITOR
    test -n "$editor"; or set editor nvim

    $editor $file
end

# Lists files under the current directory, newest first.
# Tries GNU find first, then BSD/macOS stat, then plain find.
function _recent_files
    if find . -type f -printf '' &>/dev/null
        find . -type f -printf '%T@\t%p\n' | sort -rn | cut -f2-
    else if type -q stat
        switch (uname -s)
            case Darwin FreeBSD
                find . -type f -exec stat -f '%m\t%N' {} + | sort -rn | cut -f2-
            case '*'
                find . -type f -exec stat -c '%Y\t%n' {} + | sort -rn | cut -f2-
        end
    else
        find . -type f
    end
end

function sff --description 'Fuzzy find a recent file and scp it to a destination'
    if test (count $argv) -eq 0
        echo "Usage: sff <destination> (e.g. sff host:/tmp/)" >&2
        return 1
    end

    set -l file (_recent_files | ff); or return
    test -n "$file"; or return

    scp $file $argv[1]
end

function lf --description 'lf file manager that cds to the last directory on exit'
    set -l tmp (mktemp)
    # `command` runs the real lf binary instead of this function
    command lf -last-dir-path="$tmp" $argv
    if test -f "$tmp"
        # `command cat` skips the cat -> bat alias above
        set -l dir (command cat "$tmp")
        rm -f "$tmp"
        if test -d "$dir"; and test "$dir" != (pwd)
            cd "$dir"
        end
    end
end

# =========================================================
# Smart directory navigation
# =========================================================
# omarchy-fish runs `zoxide init fish` in its init.fish, which loads
# AFTER this file (filename order). That's fine: zd only calls `z`
# when you actually run it, and by then zoxide is set up.
#
# zoxide's own cd step uses a copy of fish's original cd, not this
# alias, so `alias cd zd` doesn't cause a loop. `cd -` still works
# because zoxide's z handles `-`.
if type -q zoxide
    function zd --description 'cd that falls back to zoxide'
        # No arguments: go home
        if test (count $argv) -eq 0
            builtin cd ~; or return
            return
        end

        # One argument that is a real directory: plain cd
        if test (count $argv) -eq 1; and test -d "$argv[1]"
            builtin cd "$argv[1]"; or return
            return
        end

        # Otherwise let zoxide find a matching directory
        if not z $argv
            echo "Error: Directory not found: $argv" >&2
            return 1
        end

        printf "󱞩 "
        pwd
    end

    alias cd zd
end

# =========================================================
# Editor
# =========================================================
if type -q nvim
    alias vim nvim
    alias vi nvim

    function n --description 'Open nvim (current directory if no arguments)'
        if test (count $argv) -eq 0
            command nvim .
        else
            command nvim $argv
        end
    end
end

# =========================================================
# Tools
# =========================================================
if type -q docker
    alias d docker
else if type -q podman
    alias d podman
end

if type -q podman
    alias p podman
else if type -q docker
    alias p docker
end

if type -q rails
    alias r rails
    alias br bin/rails
end

# Laravel Sail: use ./sail if it exists, otherwise vendor/bin/sail.
# Written as a function so the check happens each time you run it.
function sail --description 'Run Laravel Sail'
    if test -f sail
        sh sail $argv
    else
        sh vendor/bin/sail $argv
    end
end

# Package Install Aliases
# Route package managers through sfw when it's installed
if type -q sfw
    alias npm 'sfw npm'
    alias npx 'sfw npx'
    alias pnpm 'sfw pnpm'
    alias pnpx 'sfw pnpx'
    alias yarn 'sfw yarn'
    alias bun 'sfw bun'
    alias bunx 'sfw bunx'
    alias nub 'sfw nub'
    alias nubx 'sfw nubx'
    alias cargo 'sfw cargo'
    alias uv 'sfw uv'
end

# =========================================================
# Git
# =========================================================
if type -q git
    alias g git

    alias gs 'git status --short --branch'
    # Note: this replaces Omarchy's ga() worktree function
    alias ga 'git add'
    alias gaa 'git add --all'

    alias gcm 'git commit -m'
    alias gcam 'git commit -a -m'
    alias gcad 'git commit -a --amend'

    alias gp 'git push'
    alias gpl 'git pull --ff-only'

    # -F quit if one screen, -X no clear on exit
    # (fish supports VAR=value before a command, same as zsh)
    alias glog 'GIT_PAGER="less -F -X" git log'
    alias gl 'GIT_PAGER="less -F -X" git log --all --decorate --oneline --graph'
end

if type -q lazygit
    alias lg lazygit
end

# =========================================================
# Video
# =========================================================

alias stream 'mpv av://v4l2:/dev/video4 --fullscreen --demuxer-lavf-o=input_format=mjpeg,framerate=30 --profile=low-latency --untimed'
