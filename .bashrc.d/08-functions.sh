# бекап папки или файла
bk() {
    if [ $# -eq 0 ]; then
        echo "Использование: bk <имя_файла_или_папки>"
        echo "               bk <файл1> <файл2> ..."
        return 1
    fi

    for item in "$@"; do
        if [ ! -e "$item" ]; then
            echo "Предупреждение: '$item' не существует, пропускаем"
            continue
        fi

        backup_name="${item}_bk"
        counter=1
        while [ -e "$backup_name" ]; do
            backup_name="${item}_bk${counter}"
            counter=$((counter + 1))
        done

        if [ -d "$item" ]; then
            cp -r "$item" "$backup_name"
            echo "Папка: $item → $backup_name"
        else
            cp "$item" "$backup_name"
            echo "Файл: $item → $backup_name"
        fi
    done
}

new-a() {
    if [ -z "$1" ]; then
        echo "Использование: new-a имя='команда'"
        echo "Пример:       new-a uxn='~/GIT/uxn11/bin/uxn11 ~/GIT/uxn11/noodle.rom'"
        return 1
    fi

    # Проверяем, что аргумент содержит '='
    if [[ "$1" != *=* ]]; then
        echo "Ошибка: нужен формат имя='команда'"
        return 1
    fi

    # Разделяем по первому '='
    local name="${1%%=*}"
    local cmd="${1#*=}"

    # Убираем обрамляющие одинарные кавычки, если они есть
    cmd="${cmd#\'}"
    cmd="${cmd%\'}"

    local target="$HOME/.bashrc.d/13-test.sh"
    mkdir -p "$(dirname "$target")"
    touch "$target"

    # Экранируем двойные кавычки и обратные слеши внутри команды
    local escaped_cmd="${cmd//\\/\\\\}"      # \ → \\
    escaped_cmd="${escaped_cmd//\"/\\\"}"    # " → \"

    # Записываем С ДВОЙНЫМИ кавычками
    echo "alias ${name}=\"${escaped_cmd}\"" >> "$target"

    # Применяем сразу в текущей сессии
    eval "alias ${name}=\"${escaped_cmd}\""

    echo "✅ Добавлено в $target:"
    echo "   alias ${name}=\"${escaped_cmd}\""
}
pwdc() {
    local p
    p=$(realpath "$1") || return 1
    if command -v wl-copy >/dev/null; then
        printf '%s' "$p" | wl-copy
    elif command -v xclip >/dev/null; then
        printf '%s' "$p" | xclip -selection clipboard
    elif command -v pbcopy >/dev/null; then
        printf '%s' "$p" | pbcopy
    else
        echo "Нет утилиты для буфера" >&2; return 1
    fi
    echo "Скопировано: $p"
}
