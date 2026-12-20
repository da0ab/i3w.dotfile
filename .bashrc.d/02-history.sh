shopt -s histappend
PROMPT_COMMAND='history -a; history -c; history -r'
export HISTCONTROL=ignoredups:ignorespace:erasedups
export HISTIGNORE="&:[ ]*:exit:ls:bsh:fg:history:clear:cd:sss:ss:la:l:ll:lt:lf"
HISTSIZE=5000
HISTFILESIZE=5000
