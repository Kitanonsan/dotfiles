# Sample .bashrc for SUSE Linux
# Copyright (c) SUSE Software Solutions Germany GmbH

# There are 3 different types of shells in bash: the login shell, normal shell
# and interactive shell. Login shells read ~/.profile and interactive shells
# read ~/.bashrc; in our setup, /etc/profile sources ~/.bashrc - thus all
# settings made here will also take effect in a login shell.
#
# NOTE: It is recommended to make language settings in ~/.profile rather than
# here, since multilingual X sessions would not work properly if LANG is over-
# ridden in every subshell.

test -s ~/.alias && . ~/.alias || true

# Custom Bash prompt
# Format: user@hostname:directory [git branch] $
PS1='\[\e[1m\]\u\[\e[0m\]'
PS1+='\[\e[1m\]@\[\e[1m\]\h\[\e[0m\]'
PS1+='\[\e[1m\]:\[\e[1;32m\]\w\[\e[0m\] '
PS1+='$(branch=$(git symbolic-ref --short HEAD 2>/dev/null); [[ -n $branch ]] && printf "\[\e[1;36m\][%s]\[\e[0m\] " "$branch")'
PS1+='\[\e[1m\]\$\[\e[0m\] '

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
