alias :q="exit"
alias ..="cd .."
alias '~'="cd ~"

alias ls="ls --group-directories-first --color=auto"
alias ll="ls -lah --group-directories-first --git --color=auto"
alias mkdir="mkdir -pv"
alias duhs="du -hs * | sort -rh"

alias myip="curl -s https://ifconfig.me"
alias localip="hostname -i"
alias weather="curl -s \"wttr.in/?0pq\""

alias v="nvim"
alias lisp="sbcl"

extract() {
    if [ -f "$1" ] ; then
        case "$1" in
            *.tar.bz2) tar xjf "$1" ;;
            *.tar.gz)  tar xzf "$1" ;;
            *.rar)     unrar x "$1" ;;
            *.tar)     tar xvf "$1" ;;
            *.tbz2)    tar xjf "$1" ;;
            *.tgz)     tar xzf "$1" ;;
            *.zip)     unzip "$1"   ;;
            *.7z)      7z x "$1"    ;;
            *)         echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

local newline=$'\n'
local parse_special='${newline}[$(date +"%R")] ($(print -rD $PWD))${newline}$ '
export PS1="${parse_special}"
setopt promptsubst

export PATH="${PATH}:${HOME}/.local/bin"

export QT_QPA_PLATFORMTHEME=qt6ct
export GTK_THEME=Adwaita-dark

if [[ -z $DISPLAY ]] && [[ $(tty) == "/dev/tty1" ]]; then
	eval $(keychain --eval id_ed25519)
	exec startx
fi
