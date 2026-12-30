-- Английские надписи. Код пишет по-русски, а этот файл следит за всеми текстами на экране и в мире и переводит их.
-- Какой сейчас язык, решает Language.luau. Пока игра на русском, здесь ничего не работает и телефон не нагружает.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Lang = require(Shared:WaitForChild("Lang"))
local Language = require(script.Parent:WaitForChild("Language"))

-- source: русский текст из кода, shown: что мы показали вместо него
type Watch = { link: RBXScriptConnection?, field: string, source: string, shown: string }
local watched: { [Instance]: Watch } = setmetatable({}, { __mode = "k" }) :: any
local places: { RBXScriptConnection } = {}
local english = false

local function watch(object: Instance)
	if watched[object] or not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
		return
	end
	local label = object :: any
	local w: Watch = { link = nil, field = if object:IsA("TextBox") then "PlaceholderText" else "Text", source = "", shown = "" } -- что ввёл сам игрок, не трогаем
	watched[object] = w
	local function apply()
		local text = label[w.field]
		if text == w.shown then
			return
		end
		w.source, w.shown = text, Lang.english(text)
		if w.shown ~= text then
			label[w.field] = w.shown
		end
	end
	w.link = label:GetPropertyChangedSignal(w.field):Connect(apply)
	apply()
end

local function update()
	if Language.english() == english then
		return
	end
	english = not english
	if english then
		for _, place in { Players.LocalPlayer:WaitForChild("PlayerGui"), workspace } do
			table.insert(places, place.DescendantAdded:Connect(watch))
			for _, object in place:GetDescendants() do
				watch(object)
			end
		end
		return
	end
	for _, link in places do
		link:Disconnect()
	end
	table.clear(places)
	for object, w in watched do
		if w.link then
			w.link:Disconnect()
		end
		local label = object :: any
		if label[w.field] == w.shown then
			label[w.field] = w.source
		end
	end
	table.clear(watched)
end

Players.LocalPlayer:GetAttributeChangedSignal("Lang"):Connect(update)
update()
