-- Перевод надписей. Код пишет по-русски, а Localize.client.luau переводит то, что появилось на экране.
-- Новая русская надпись: добавь строку в LangEn.luau. Без Roblox API, тесты tests/lang.luau и tests/lang.py.
local En = require("./LangEn")

local Lang = {}

-- Языки, где показываем русский. Всем остальным английский.
local RUSSIAN = { ru = true, be = true, kk = true }
function Lang.isRussian(locale: string): boolean
	return RUSSIAN[string.sub(string.lower(locale), 1, 2)] == true
end

-- Шаблоны с {}: чем больше в них своих букв, тем раньше проверяем.
type Template = { pattern: string, out: string, weight: number, lines: boolean }
local templates: { Template } = {}
for ru, en in En do
	if string.find(ru, "{}", 1, true) then
		local pattern = string.gsub(ru, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
		pattern = string.gsub(pattern, "{}", "(.-)")
		table.insert(templates, { pattern = "^" .. pattern .. "$", out = en, weight = #string.gsub(ru, "{}", ""), lines = string.find(ru, "\n", 1, true) ~= nil })
	end
end
table.sort(templates, function(a, b)
	if a.weight ~= b.weight then
		return a.weight > b.weight
	end
	return a.pattern < b.pattern
end)

local function cyrillic(text: string): boolean
	return string.find(text, "[\208\209]") ~= nil
end

local cache: { [string]: string } = {}
local cached = 0

local translate: (string, number) -> string
local function work(text: string, depth: number): string
	if not cyrillic(text) then
		return text
	end
	local ready = En[text]
	if ready then
		return ready
	elseif depth > 6 then
		return text
	end
	-- Перевод принимаем, если в нём не осталось русских букв. Иначе запоминаем первую попытку: в ней может быть имя игрока.
	local spare: string? = nil
	local function fits(result: string): boolean
		if cyrillic(result) then
			spare = spare or result
			return false
		end
		return true
	end
	local lines = string.find(text, "\n", 1, true) ~= nil
	for _, t in templates do
		-- Многострочный текст сверяем только с многострочными шаблонами, остальное переводим построчно.
		local found = if t.lines == lines then { string.match(text, t.pattern) } else {}
		if found[1] then
			local i = 0
			local result = string.gsub(t.out, "{}", function()
				i += 1
				return translate(found[i], depth + 1)
			end)
			if fits(result) then
				return result
			end
		end
	end
	for _, separator in { "\n", " · ", "  ", ", " } do
		if string.find(text, separator, 1, true) then
			local list = string.split(text, separator)
			for i, piece in list do
				list[i] = translate(piece, depth + 1)
			end
			local result = table.concat(list, separator)
			if fits(result) then
				return result
			end
		end
	end
	return spare or text
end

-- Помним и целые надписи, и куски: в таблице гонки меняется одна цифра, остальное готово.
translate = function(text, depth)
	local ready = cache[text]
	if not ready then
		if cached > 1500 then -- числа в надписях меняются, память бережём
			table.clear(cache)
			cached = 0
		end
		ready = work(text, depth)
		cache[text] = ready
		cached += 1
	end
	return ready
end

function Lang.english(text: string): string
	return if cyrillic(text) then translate(text, 0) else text
end

return Lang
