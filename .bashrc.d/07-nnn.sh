# --- nnn configuration ---

# nnn cd on quit + авто-FIFO (-a) + скрытые файлы (-H)
n() {
    export NNN_TMPFILE="${XDG_CONFIG_HOME:-$HOME/.config}/nnn/.lastd"
    mkdir -p "$(dirname "$NNN_TMPFILE")"
    command nnn -aHx "$@"

    if [ -f "$NNN_TMPFILE" ]; then
        source "$NNN_TMPFILE"
        rm -f "$NNN_TMPFILE"
    fi
}

# Plugins
export NNN_PLUG='f:finder;o:fzopen;p:preview-tui;d:diffs;v:imgview;u:!udiskie-umount -a;m:udiskie-start'

# GUI / opener (раскомментируйте NNN_OPENER только если файл nuke существует)
export GUI=1
# export NNN_OPENER="$HOME/.config/nnn/plugins/nuke"

# Превью в терминале суровом
# export NNN_PREVIEWIMGPROG=chafa

# Preview настройки
export NNN_TERMINAL=alacritty
export NNN_SPLIT=v
export NNN_SPLITSIZE=60

# Colors (8-color palette)
export NNN_COLORS="12345678"
export NNN_ARCHIVE="\\.(7z|a|ace|alz|arc|arj|bz|bz2|cab|cpio|deb|gz|jar|lha|lz|lzh|lzma|lzo|rar|rpm|rz|t7z|tar|tbz|tbz2|tgz|tlz|txz|tZ|tzo|war|xpi|xz|Z|zip)$"

# File colors (LS_COLORS-подобная раскраска)
BLK="0B" CHR="0B" DIR="04" EXE="06" REG="00" HARDLINK="06" SYMLINK="06" MISSING="00" ORPHAN="09" FIFO="06" SOCK="0B" OTHER="06"
export NNN_FCOLORS="$BLK$CHR$DIR$EXE$REG$HARDLINK$SYMLINK$MISSING$ORPHAN$FIFO$SOCK$OTHER"


