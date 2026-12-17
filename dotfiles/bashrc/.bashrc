# Standalone Bash Configuration (Omarchy-free)

# Custom user exports, aliases, and functions

export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --exclude .git'

# Yazi integration to change terminal directory on exit
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# Custom Aliases
alias diff="diff --color=auto"
alias rm="rm -ri"
alias mv="mv -i"
alias nv="nvim"
alias df='df -h'
alias free='free -m'
alias ls="eza --icons"
alias ll="eza -lh --icons --git"
alias la="eza -lah --icons --git"
alias cat="bat"
alias -- -='cd -'
alias mkd="mkdir -p"
alias cl="clear"
alias find="fd -H"
alias fzf="fzf --preview 'bat --style=numbers --color=always {}'"
alias fuck="sudo pacman -Rs"
alias audio="alsamixer"
alias nvbash="nv dotfiles/bashrc/.bashrc"

alias arduino-ide='arduino-ide --no-sandbox --disable-gpu --ozone-platform=x11'

# Git Aliases
alias gpush="git push"
alias gpull="git pull --prune"
alias gc="git commit -m"
alias ga="git add ."
alias fixgit-to-ssh='git remote set-url origin git@github.com:$(git remote get-url origin | sed "s/.*github.com[\/:]//;s/\.git$//").git'

export PATH=$PATH:/home/luchho/.spicetify
