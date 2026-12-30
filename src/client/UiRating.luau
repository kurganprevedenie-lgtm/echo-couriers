-- Страницы главного меню: рейтинг всех игроков и личная статистика. Числа присылает сервер (Top.luau), что считаем решает shared/Score.luau.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Friends = require(Shared:WaitForChild("Friends"))
local Level = require(Shared:WaitForChild("Level"))
local Postcards = require(Shared:WaitForChild("Postcards"))
local Score = require(Shared:WaitForChild("Score"))
local Stars = require(Shared:WaitForChild("Stars"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local rgb = Color3.fromRGB
local INK, CREAM, MINT, SLATE, GOLD = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187), rgb(56, 74, 105), rgb(255, 206, 78)
local MEDALS = { rgb(255, 206, 78), rgb(200, 212, 230), rgb(226, 150, 92) } -- золото, серебро, бронза
local TABS = { { id = "stars", name = "Звёзды", icon = "⭐" }, { id = "trips", name = "Посылки", icon = "📦" }, { id = "wins", name = "Победы", icon = "🏆" }, { id = "time", name = "Рекорды", icon = "⏱️" } }
local ROW = 46

local UiRating = {}
local lastTab, lastMap = "stars", 1 -- что игрок смотрел в прошлый раз

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end
local function box(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3, radius: number): Frame
	local f = Instance.new("Frame")
	f.Name, f.BorderSizePixel, f.BackgroundColor3 = name, 0, color
	f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	corner(f, radius)
	f.Parent = parent
	return f
end
local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, size: number, color: Color3, align: Enum.TextXAlignment?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	l.Font, l.TextSize, l.TextColor3, l.TextTruncate = Enum.Font.GothamBlack, size, color, Enum.TextTruncate.AtEnd
	l.TextXAlignment = align or Enum.TextXAlignment.Center
	l.Text = text
	l.Parent = parent
	return l
end
local function button(parent: Instance, name: string, text: string, x: number, y: number, w: number, h: number, act: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name, b.Position, b.Size = name, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	b.BackgroundColor3, b.TextColor3, b.Font, b.TextSize, b.Text = SLATE, CREAM, Enum.Font.GothamBlack, 19, text
	corner(b, 12)
	b.Parent = parent
	b.Activated:Connect(act)
	return b
end
local function face(parent: Instance, id: number, x: number, y: number, size: number)
	local image = Instance.new("ImageLabel")
	image.Name, image.BorderSizePixel, image.BackgroundColor3 = "Face", 0, INK
	image.Position, image.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(size, size)
	image.Image = if id > 0 then `rbxthumb://type=AvatarHeadShot&id={id}&w=100&h=100` else ""
	corner(image, size / 2)
	image.Parent = parent
end

-- Лист поверх меню. draw заново рисует его, когда телефон повернули. Возвращает функцию, которая убирает лист.
local function sheet(gui: any, name: string, draw: (page: Frame, w: number, h: number, wide: boolean) -> ()): () -> ()
	local page: Frame? = nil
	local shown: boolean? = nil
	local scale: any = nil
	local function fit()
		local size = gui.AbsoluteSize
		local wide = size.X > size.Y
		local w, h = if wide then 660 else 430, if wide then 400 else 700
		if wide ~= shown then
			shown = wide
			if page then
				page:Destroy()
			end
			local new = box(gui, name, 0, 0, w, h, INK, 22)
			new.AnchorPoint, new.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			local rim = Instance.new("UIStroke")
			rim.Color, rim.Thickness = GOLD, 4
			rim.Parent = new
			scale = Instance.new("UIScale")
			scale.Parent = new
			page = new
			draw(new, w, h, wide)
		end
		scale.Scale = math.min(size.X / (w + 20), size.Y / (h + 16), 1.6)
	end
	fit()
	local link = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	return function()
		link:Disconnect()
		if page then
			page:Destroy()
		end
	end
end

local function amount(board: string, value: number): string
	local n = Score.shown(board, value)
	return if board == "time" then `{string.format("%.1f", n)} с` else tostring(n)
end

-- Рейтинг: четыре таблицы, внизу всегда твоя строка. onBack: игрок вернулся в меню.
function UiRating.board(gui: any, onBack: () -> ()): () -> ()
	return sheet(gui, "RatingPage", function(page, w, h, _)
		button(page, "Back", "Назад", 14, 12, 104, 44, onBack)
		local heading = label(page, "КТО КРУЧЕ", 126, 12, w - 140, 44, 27, GOLD)
		heading.TextWrapped = true
		local tabs = {}
		local list = Instance.new("ScrollingFrame")
		list.Name, list.BackgroundTransparency, list.BorderSizePixel = "List", 1, 0
		list.Position, list.Size = UDim2.fromOffset(14, 114), UDim2.fromOffset(w - 28, h - 114 - 66)
		list.ScrollBarThickness, list.ScrollBarImageColor3, list.ScrollingDirection = 6, GOLD, Enum.ScrollingDirection.Y
		list.CanvasSize = UDim2.fromOffset(0, 0)
		list.Parent = page
		local foot = Instance.new("Frame")
		foot.Name, foot.BackgroundTransparency, foot.Size = "Row", 1, UDim2.fromScale(1, 1)
		foot.Parent = box(page, "Mine", 14, h - 58, w - 28, ROW, SLATE, 12)
		local icon = "⭐"
		local asked = 0

		local function row(parent: Instance, place: number?, id: number, name: string, value: string, mine: boolean)
			local color = if place and MEDALS[place] then MEDALS[place] else CREAM
			label(parent, if place then tostring(place) else "50+", 4, 0, 52, ROW, 21, color)
			face(parent, id, 60, 5, 36)
			label(parent, name, 106, 0, w - 28 - 106 - 146, ROW, 19, if mine then MINT else CREAM, Enum.TextXAlignment.Left)
			label(parent, `{value} {icon}`, w - 28 - 146, 0, 132, ROW, 19, color, Enum.TextXAlignment.Right)
		end
		local function say(text: string)
			label(list, text, 0, 30, w - 28, 40, 20, CREAM)
		end

		local arrows = {}
		local function show()
			asked += 1
			local turn, board, map = asked, lastTab, Level.ids[lastMap]
			for i, tab in TABS do
				local on = tab.id == board
				tabs[i].BackgroundColor3, tabs[i].TextColor3 = if on then GOLD else SLATE, if on then INK else CREAM
				icon = if on then tab.icon else icon
			end
			for _, arrow in arrows do
				arrow.Visible = board == "time"
			end
			heading.Text = if board == "time" then Level.nameOf(map) else "КТО КРУЧЕ"
			heading.Size = UDim2.fromOffset(w - 140 - (if board == "time" then 116 else 0), 44)
			heading.TextSize = if board == "time" then 18 else 27
			list:ClearAllChildren()
			foot:ClearAllChildren()
			list.CanvasPosition, list.CanvasSize = Vector2.new(0, 0), UDim2.fromOffset(0, 0)
			say("Загружаю…")
			task.spawn(function()
				local data = PetData.ask("top", board, map)
				if turn ~= asked or not page.Parent then
					return -- уже открыли другую таблицу или закрыли страницу
				end
				list:ClearAllChildren()
				local me = Players.LocalPlayer
				if not data or not data.rows then
					say("Не загрузилось. Зайди чуть позже")
					return
				elseif #data.rows == 0 then
					say(if data.ok then "Пока пусто. Стань первым!" else "Не загрузилось. Зайди чуть позже")
				end
				for i, one in data.rows do
					local mine = one.id == me.UserId
					local line = box(list, "Row" .. i, 0, (i - 1) * (ROW + 4), w - 28 - 10, ROW, if mine then rgb(40, 84, 96) else rgb(34, 44, 72), 12)
					row(line, i, one.id, if one.name ~= "" then one.name else "Курьер", amount(board, one.value), mine)
				end
				list.CanvasSize = UDim2.fromOffset(0, #data.rows * (ROW + 4))
				if data.mine then
					row(foot, data.mine.place, me.UserId, me.DisplayName, amount(board, data.mine.value), true)
				else
					label(foot, "Тебя тут пока нет", 0, 0, w - 28, ROW, 19, CREAM)
				end
			end)
		end
		local width = (w - 28 - 3 * 6) / #TABS
		for i, tab in TABS do
			tabs[i] = button(page, "Tab" .. i, tab.name, 14 + (i - 1) * (width + 6), 64, width, 42, function()
				lastTab = tab.id
				Sounds.menu(true)
				show()
			end)
			tabs[i].TextSize = 17
		end
		for i, step in { -1, 1 } do
			arrows[i] = button(page, if step < 0 then "Previous" else "Next", if step < 0 then "<" else ">", w - 126 + (i - 1) * 58, 12, 54, 44, function()
				lastMap = (lastMap - 1 + step) % #Level.ids + 1
				show()
			end)
		end
		show()
	end)
end

local function count(set: any): number
	local n = 0
	for _, has in set or {} do
		n += if has then 1 else 0
	end
	return n
end

-- Личная статистика: крупное число и подпись.
function UiRating.stats(gui: any, onBack: () -> ()): () -> ()
	local tiles: { TextLabel } = {}
	local function fill()
		local v = PetData.view or {}
		local s = Score.repair(v.stats)
		local cards = 0
		for _, words in Postcards.story do
			cards += #words
		end
		local minutes = s.time // 60
		local pets = 0
		for _ in v.pets or {} do
			pets += 1
		end
		local values = {
			tostring(v.trips or 0), tostring(s.shifts), `{Stars.total(v.maps)}/{#Level.ids * 3}`, tostring(s.wins),
			tostring(s.races), tostring(s.tricks), tostring(s.crashes), if minutes >= 60 then `{minutes // 60} ч {minutes % 60} мин` else `{minutes} мин`,
			tostring(pets), `{Friends.count(v.friends or {})}/{Friends.total}`, `{count(v.cards)}/{cards}`, tostring(v.streak or 0),
		}
		for i, text in values do
			if tiles[i] then
				tiles[i].Text = text
			end
		end
	end
	local close = sheet(gui, "StatsPage", function(page, w, h, wide)
		button(page, "Back", "Назад", 14, 12, 104, 44, onBack)
		local me = Players.LocalPlayer
		face(page, me.UserId, 132, 12, 44)
		label(page, me.DisplayName, 188, 12, w - 202, 44, 25, GOLD, Enum.TextXAlignment.Left)
		local names = { "Посылки", "Смены", "Звёзды", "Победы в гонках", "Гонки", "Трюки", "Аварии", "В игре", "Питомцы", "Знакомые", "Открытки", "Дней подряд" }
		local icons = { "📦", "🏁", "⭐", "🏆", "🏎️", "✨", "💥", "⏱️", "🐾", "👋", "💌", "🔥" }
		local columns = if wide then 4 else 2
		local rows = #names / columns
		local tw, th = (w - 28 - (columns - 1) * 8) / columns, (h - 66 - 14 - (rows - 1) * 8) / rows
		for i, name in names do
			local tile = box(page, "Tile" .. i, 14 + (i - 1) % columns * (tw + 8), 66 + (i - 1) // columns * (th + 8), tw, th, rgb(34, 44, 72), 14)
			label(tile, icons[i], 0, th / 2 - 42, tw, 28, 22, CREAM)
			tiles[i] = label(tile, "0", 4, th / 2 - 14, tw - 8, 30, 25, CREAM)
			label(tile, name, 4, th / 2 + 16, tw - 8, 22, 14, MINT)
		end
		fill()
	end)
	local link = PetData.changed:Connect(fill)
	return function()
		link:Disconnect()
		close()
	end
end

return UiRating
