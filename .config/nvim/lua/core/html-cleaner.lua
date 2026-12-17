-- ~/.config/nvim/lua/core/html-cleaner.lua
local M = {}

-- ============================================================
-- Таблицы замен
-- ============================================================

-- HTML-сущности -> UTF-8
local entity_replacements = {
	["&amp;"] = "&",
	["&lt;"] = "<",
	["&gt;"] = ">",
	["&quot;"] = '"',
	["&#39;"] = "'",
	["&apos;"] = "'",
	["&nbsp;"] = " ",
	["&copy;"] = "©",
	["&reg;"] = "®",
	["&trade;"] = "™",
	["&mdash;"] = "—",
	["&ndash;"] = "–",
	["&hellip;"] = "…",
	["&laquo;"] = "«",
	["&raquo;"] = "»",
	["&bull;"] = "•",
	["&euro;"] = "€",
	["&pound;"] = "£",
	["&yen;"] = "¥",
	["&sect;"] = "§",
	["&deg;"] = "°",
	["&plusmn;"] = "±",
	["&times;"] = "×",
	["&divide;"] = "÷",
}

-- Замены тегов (упорядоченный список: old -> new)
local tag_replacements = {
	{ "b", "strong" },
	{ "i", "em" },
	{ "u", "em" },
	{ "strike", "del" },
	{ "s", "del" },
	{ "h1", "p" },
	{ "h2", "p" },
	{ "h3", "p" },
	{ "h4", "p" },
	{ "h5", "p" },
	{ "h6", "p" },
	{ "big", "strong" },
	{ "small", "em" },
	{ "center", "p" },
	{ "div", "p" },
}

-- Теги, которые полностью разворачиваются (удаляются, содержимое остаётся)
local unwrap_tags = { "span", "font" }

-- Теги, у которых НЕ срезаем атрибуты (только перечисленные)
local keep_attrs_tags = {
	a = { "href", "title", "target", "rel" },
	img = { "src", "alt", "title", "width", "height" },
}

-- ============================================================
-- Пользовательские регекспы для финальной зачистки мусора.
-- Каждый элемент: { паттерн (Lua), замена (строка) }
-- Паттерн — это Lua-паттерн (не PCRE!), т.е. %s, %d, %a и т.п.
-- Если нужен буквальный текст — экранируйте «магические» символы через %.
-- Замена — gsub-строка: %0 = всё совпадение, %1..%9 = группы, %% = литерал %.
-- ============================================================
local final_cleanup_patterns = {
	-- HTML-комментарии
	{ "<!%-%-.-%-%->", "" },

	-- Одиночные <br>, <br/>, <br />
	{ "<br%s*/?>", "" },

	-- <hr>, <hr/>
	{ "<hr%s*/?>", "" },

	-- Невидимые символы: zero-width space (U+200B), BOM (U+FEFF)
	{ "[\226\128\139\239\187\191]", "" },

	-- Множественные пробелы -> один
	{ "  +", " " },

	-- Пробелы перед закрывающим тегом: "text </p>" -> "text</p>"
	{ "%s+</", "</" },

	-- Trailing whitespace
	{ "[ \t]+\n", "\n" },

	-- Пустые строки (2+ подряд) -> одна
	{ "\n\n+", "\n" },

	-- Мусор из MS Word
	{ "<o:p[^>]*>.-</o:p%s*>", "" },
	{ "<w:[^>]*>.-</w:[^>]*>", "" },

	-- Конкретный экзотический тег целиком (с содержимым)
	-- { "<marquee[^>]*>.-</marquee%s*>", "" },
}

-- ============================================================
-- Вспомогательные функции
-- ============================================================

-- Срез строки с 1-based байтовых индексов (как у getpos)
local function slice(s, from_col, to_col)
	if from_col < 1 then
		from_col = 1
	end
	if to_col > #s then
		to_col = #s
	end
	if from_col > to_col then
		return ""
	end
	return string.sub(s, from_col, to_col)
end

-- Срезать атрибуты, кроме разрешённых (a/img)
local function strip_attributes(text)
	return text:gsub("<(%/?)([%w%-]+)([^>]*)>", function(slash, tag, attrs)
		tag = tag:lower()
		if slash == "/" or attrs == "" then
			return "<" .. slash .. tag .. attrs .. ">"
		end

		local allowed = keep_attrs_tags[tag]
		if not allowed then
			return "<" .. slash .. tag .. ">"
		end

		local kept = {}
		for _, name in ipairs(allowed) do
			local value = attrs:match(name .. '%s*=%s*"([^"]*)"')
				or attrs:match(name .. "%s*=%s*'([^']*)'")
				or attrs:match(name .. "%s*=%s*([^%s>]+)")
			if value then
				table.insert(kept, name .. '="' .. value .. '"')
			end
		end

		if #kept == 0 then
			return "<" .. slash .. tag .. ">"
		end
		return "<" .. slash .. tag .. " " .. table.concat(kept, " ") .. ">"
	end)
end

-- Замена HTML-сущностей (ключи экранируем, т.к. содержат «магические» символы)
local function replace_entities(text)
	for entity, utf8 in pairs(entity_replacements) do
		text = text:gsub(entity:gsub("%p", "%%%0"), utf8)
	end
	return text
end

-- Замена тегов (открывающих и закрывающих)
local function replace_tags(text)
	for _, pair in ipairs(tag_replacements) do
		local old, new = pair[1], pair[2]

		-- Открывающие: <b>, <b class="x">, <b/>
		text = text:gsub("<(" .. old .. ")([^>]*)>", function(tag, attrs)
			-- Не трогаем теги с общим префиксом: <big> при замене b, <body> и т.п.
			if attrs == "" or attrs:match("^[%s/]") then
				return "<" .. new .. attrs .. ">"
			end
			return nil
		end)

		-- Закрывающие: </b>, </b >
		text = text:gsub("</(" .. old .. ")%s*>", "</" .. new .. ">")
	end
	return text
end

-- Полное разворачивание тегов из unwrap_tags (содержимое сохраняется)
local function unwrap_all(text)
	for _, tag in ipairs(unwrap_tags) do
		text = text:gsub("<" .. tag .. "%s*[^>]*>", "")
		text = text:gsub("</" .. tag .. "%s*>", "")
	end
	return text
end

-- Удаление пустых пар тегов (внутри только пробельные, включая U+00A0)
-- Цикл, чтобы убирать каскады вроде <strong><em> </em></strong>
local function remove_empty_tags(text)
	local ws = "[%s\194\160]*"
	local changed = true
	while changed do
		changed = false
		-- <tag ...> ... </tag> — только пробелы внутри
		text = text:gsub("<([%w%-]+)[^>]*>(" .. ws .. ")</%1%s*>", function(_)
			changed = true
			return ""
		end)
		-- <tag ...></tag> — вообще пусто
		text = text:gsub("<([%w%-]+)[^>]*></%1%s*>", function(_)
			changed = true
			return ""
		end)
	end
	return text
end

-- Схлопывание дублей: <strong><strong>x</strong></strong> -> <strong>x</strong>
local function collapse_nested_duplicates(text)
	local changed = true
	while changed do
		changed = false
		-- С атрибутами у внешнего
		text = text:gsub("<([%w%-]+)([^>]*)>%s*<(%1)([^>]*)>(.-)</%3%s*></%1%s*>", function(tag, a1, _same, _a2, inner)
			changed = true
			return "<" .. tag .. a1 .. ">" .. inner .. "</" .. tag .. ">"
		end)
		-- Без атрибутов
		text = text:gsub("<(%w+)>%s*<(%1)>(.-)</%2%s*></%1%s*>", function(tag, _same, inner)
			changed = true
			return "<" .. tag .. ">" .. inner .. "</" .. tag .. ">"
		end)
	end
	return text
end

-- Схлопывание вложенных <p><p>x</p></p> (актуально после div -> p)
local function collapse_nested_p(text)
	local changed = true
	while changed do
		changed = false
		text = text:gsub("<p>%s*<p>(.-)</p>%s*</p>", function(inner)
			changed = true
			return "<p>" .. inner .. "</p>"
		end)
	end
	return text
end

-- ============================================================
-- Главная функция
-- ============================================================

function M.clean_selection()
	-- Читаем ТЕКУЩЕЕ выделение через getpos("v")/getpos("."),
	-- а не marks '< / '>, которые обновляются только после выхода из режима.
	local vpos = vim.fn.getpos("v")
	local cpos = vim.fn.getpos(".")

	local s_line, s_col = vpos[2], vpos[3]
	local e_line, e_col = cpos[2], cpos[3]

	-- Нормализуем направление (могли выделять снизу вверх)
	if s_line > e_line or (s_line == e_line and s_col > e_col) then
		s_line, e_line = e_line, s_line
		s_col, e_col = e_col, s_col
	end

	-- Выходим из визуального режима ДО изменения буфера
	vim.cmd("normal! \27")

	local lines = vim.fn.getline(s_line, e_line)
	if #lines == 0 then
		print("Нет выделенного текста")
		return
	end

	-- Обрезка по колонкам (1-based байтовые индексы)
	if #lines == 1 then
		lines[1] = slice(lines[1], s_col, e_col)
	else
		lines[1] = slice(lines[1], s_col, #lines[1])
		lines[#lines] = slice(lines[#lines], 1, e_col)
	end

	local text = table.concat(lines, "\n")

	-- 1. Сущности -> UTF-8 (чтобы &nbsp; стал пробелом для зачистки)
	text = replace_entities(text)

	-- 2. Срез атрибутов (кроме a/img)
	text = strip_attributes(text)

	-- 3. Замена тегов (b->strong, div->p, ...)
	text = replace_tags(text)

	-- 4. Разворачивание span/font
	text = unwrap_all(text)

	-- 5. Стабилизационный цикл: пустые, дубли, вложенные <p>
	local prev
	repeat
		prev = text
		text = remove_empty_tags(text)
		text = collapse_nested_duplicates(text)
		text = collapse_nested_p(text)
	until text == prev

	-- 6. Пользовательская финальная зачистка
	for _, rule in ipairs(final_cleanup_patterns) do
		local pattern, replacement = rule[1], rule[2] or ""
		text = text:gsub(pattern, replacement)
	end

	-- Записываем обратно
	local new_lines = vim.split(text, "\n")
	vim.fn.setline(s_line, new_lines)
end

function M.setup()
	vim.keymap.set("v", "<leader>cl", function()
		M.clean_selection()
	end, { desc = "Clean HTML selection" })
end

return M
