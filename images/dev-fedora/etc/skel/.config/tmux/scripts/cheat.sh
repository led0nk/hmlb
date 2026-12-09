#!/usr/bin/env bash

# tldr cheat sheet: pick a command, result shown in the popup
set -u

cmd=$(printf '%s\n' tmux zsh bash nvim go git grep find rg kubectl docker curl ssh sed awk | fzf --header 'cheat sheet (Esc = quit)')
[ -n "$cmd" ] || exit 0
tldr "$cmd"
