alias ..='cd ..'
alias ...='cd ../..'

alias l='lsd -a --tree --depth 1'
alias ll='lsd -l'
alias lll='lsd'
alias la='lsd -la'
alias lt='lsd -a --tree'
alias ls='ls --color=auto'

alias mkdir='mkdir -p -v'
alias cp='cp --preserve=all'
alias cpv='cp --preserve=all -v'
alias cpr='cp --preserve=all -R'

alias t='date & cal'

alias pa='ps ax'
alias k='kill'
alias kk='killall -SIGTERM'
alias kkk='kill -s KILL'

alias bsh='source ~/.bashrc'
alias bin='chmod +x -R '
alias okno='xprop | grep WM_CLASS'
alias win='xprop | grep WM_CLASS'
alias c='clear'
alias q='exit'
alias host='nvim /etc/hosts'

alias vv='nvim'
alias gg='gvim 2>/dev/null'
alias nano='nvim'
alias mm='mocp'
alias m='alsamixer'

alias ppp='python3'
alias pv='source .venv/bin/activate'
alias pvg='source ~/.venv/bin/activate'

alias gs='git status'
alias gc='git clone'
alias mk='make && sudo make install'

alias new='sudo apt-get update && sudo apt-get upgrade'
alias inst='sudo apt-get update && sudo apt-get install'
alias deb='sudo dpkg -i'
alias list='nvim /etc/apt/sources.list'

alias comp='sudo lshw -html > system_info.html'
alias about='uname -a & lsb_release -a & ifconfig -a'

alias open-secret='gocryptfs ~/soft/pass/secret ~/soft/pass/open-secret && cp ~/soft/pass/open-secret/sitemanager.xml ~/.config/filezilla/sitemanager.xml'
alias secret='rm -f ~/.config/filezilla/sitemanager.xml && fusermount -u ~/soft/pass/open-secret'
