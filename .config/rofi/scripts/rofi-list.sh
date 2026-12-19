#!/usr/bin/env bash
set -euo pipefail

LISTFILE="$HOME/.config/rofi/scripts/list.txt"
MENUTITLE="Neovim"

# Создаем директорию и файл, если их нет
mkdir -p "$(dirname "$LISTFILE")"
touch "$LISTFILE"

# Читаем строки, убирая комментарии, пустые строки и крайние пробелы
mapfile -t entries < <(awk '
  /^[[:space:]]*(#|$)/ { next }
  { gsub(/^[[:space:]]+|[[:space:]]+$/, ""); print }
' "$LISTFILE")

[ "${#entries[@]}" -eq 0 ] && exit 0

# Показываем меню
choice=$(printf '%s\n' "${entries[@]}" | rofi -dmenu -i -p "$MENUTITLE" -theme-str 'window {width: 60ch;}' || true)
[ -z "${choice:-}" ] && exit 0

# Раскрыть ~ в путь
case "$choice" in
  "~/"*|"~") choice="${choice/#\~/$HOME}" ;;
esac

# Открыть выбор в alacritty + nvim
setsid -f alacritty -e nvim -- "$choice" >/dev/null 2>&1
