-- Окно питомцев: сундуки с лентой, коллекция и магазин. Сундук и появление питомца показывает PetRoom.
-- Всё нарисовано на поле 960×540 и целиком уменьшается под экран, поэтому на телефоне выглядит так же.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local ChestModel = require(Shared:WaitForChild("ChestModel"))
local Collections = require(Shared:WaitForChild("Collections"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local PetRules = require(Shared:WaitForChild("PetRules"))
local Pets = require(Shared:WaitForChild("Pets"))
local Quests = require(Shared:WaitForChild("Quests"))
local Season = require(Shared:WaitForChild("Season"))
local Shop = require(Shared:WaitForChild("Shop"))
local UiReceipt = require(script.Parent:WaitForChild("UiReceipt"))
local SkinModel = require(Shared:WaitForChild("SkinModel"))
local Skins = require(Shared:WaitForChild("Skins"))
local Stars = require(Shared:WaitForChild("Stars"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local PetRoom = require(script.Parent:WaitForChild("PetRoom"))
local PetSounds = require(script.Parent:WaitForChild("PetSounds"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))
local UiGarage = require(script.Parent:WaitForChild("UiGarage"))
local Pad = require(script.Parent:WaitForChild("Pad"))

local rgb, V2 = Color3.fromRGB, Vector2.new
local INK, NIGHT, SLATE, CREAM = rgb(23, 30, 50), rgb(32, 40, 70), rgb(56, 74, 105), rgb(255, 241, 202)
local MINT, ORANGE, BLUE, GOLD, GREY = rgb(79, 238, 187), rgb(255, 154, 53), rgb(110, 205, 255), rgb(255, 206, 78), rgb(120, 134, 165)
local COLORS = PetRoom.COLORS

local UiPets = { open = false }
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Мелкие помощники ----------------------------------------------------------------
local function new(class: string, parent: Instance?, props: { [string]: any }): any
	local o = Instance.new(class) :: any
	for name, value in props do
		o[name] = value
	end
	o.Parent = parent
	return o
end
local function round(o: Instance, radius: number)
	new("UICorner", o, { CornerRadius = UDim.new(0, radius) })
end
local function edge(o: Instance, color: Color3, thickness: number): UIStroke
	return new("UIStroke", o, { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function frame(parent: Instance, x: number, y: number, w: number, h: number, color: Color3, radius: number?): Frame
	local f = new("Frame", parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0 })
	round(f, radius or 14)
	return f
end
local function text(parent: Instance, x: number, y: number, w: number, h: number, value: string, size: number, color: Color3?, font: Enum.Font?): TextLabel
	return new("TextLabel", parent, {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = value, TextSize = size,
		TextColor3 = color or CREAM, Font = font or Enum.Font.GothamBold, TextWrapped = true,
	})
end
local function button(parent: Instance, x: number, y: number, w: number, h: number, value: string, size: number, color: Color3, onClick: () -> ()): TextButton
	local b = new("TextButton", parent, {
		Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, Text = value, TextSize = size,
		TextColor3 = INK, Font = Enum.Font.GothamBlack, BorderSizePixel = 0,
	})
	round(b, 12)
	edge(b, INK, 3)
	b.Activated:Connect(onClick)
	return b
end
local function enable(b: TextButton, on: boolean, color: Color3)
	b.Active, b.AutoButtonColor = on, on
	b.BackgroundColor3 = if on then color else SLATE
	b.TextColor3 = if on then INK else GREY
end
-- Монета нарисована, чтобы одинаково выглядеть на любом телефоне.
local function coin(parent: Instance, x: number, y: number, d: number)
	local c = frame(parent, x, y, d, d, GOLD, d)
	edge(c, rgb(214, 140, 40), 2)
	frame(c, d * 0.3, d * 0.3, d * 0.4, d * 0.4, rgb(255, 236, 160), d)
end

-- Окошко с моделью: питомец или сундук.
-- Модели в окошках собираем понемногу каждый кадр, иначе на телефоне вкладка открывается рывком.
local waiting: { () -> () } = {}
local function soon(holder: GuiObject, make: () -> ViewportFrame)
	table.insert(waiting, function()
		if holder.Parent then -- карточку могли уже убрать
			make().ZIndex = 0 -- надписи карточки остаются сверху
		end
	end)
end
local function buildSome()
	local start = os.clock()
	repeat
		local make = table.remove(waiting, 1)
		if make then
			make()
		end
	until not make or os.clock() - start > 0.003
end

type Window = { gui: ViewportFrame, body: any, isChest: boolean }
local function window(parent: Instance, id: string, dark: boolean?): Window
	local v = new("ViewportFrame", parent, {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = rgb(190, 190, 205), LightColor = rgb(255, 250, 240), LightDirection = Vector3.new(0.5, -1, 1),
	})
	local isChest = Pets.chestById[id] ~= nil and not Pets.byId[id]
	local body = if isChest then ChestModel.new(id) else PetModel.new(id, 1, dark)
	body.model.Parent = v
	local camera = new("Camera", v, {
		FieldOfView = 34,
		CFrame = if isChest then CFrame.lookAt(Vector3.new(-5, 5.5, -11.5), Vector3.new(0, 1.9, 0)) else CFrame.lookAt(Vector3.new(-2.9, 3.1, -7.4), Vector3.new(0, 1.6, 0.15)),
	})
	v.CurrentCamera = camera
	return { gui = v, body = body, isChest = isChest }
end

-- Экран ------------------------------------------------------------------------------
local gui = new("ScreenGui", nil, { Name = "PetsUi", ResetOnSpawn = false, DisplayOrder = 200, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
local page = new("Frame", gui, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(960, 540), BackgroundTransparency = 1 })
local pageScale = new("UIScale", page, {})
local function fit()
	local size = gui.AbsoluteSize
	pageScale.Scale = math.max(math.min(size.X / 960, size.Y / 540, 2), 0.2)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
-- Вспышка на весь экран
local flashGui = new("ScreenGui", nil, { Name = "PetsFlash", ResetOnSpawn = false, DisplayOrder = 190, Enabled = false, ScreenInsets = Enum.ScreenInsets.None })
local flash = new("Frame", flashGui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 })

local closing = 0
local busy = false -- идёт лента или появление
local tab = "chests"
local chestIndex = 1
local panels: { [string]: Frame } = {}
local tabs: { [string]: TextButton } = {}
local refresh: () -> ()

-- Короткое сообщение сверху
local toastLabel = text(page, 230, 104, 500, 40, "", 20, INK, Enum.Font.GothamBlack)
toastLabel.BackgroundTransparency, toastLabel.BackgroundColor3, toastLabel.ZIndex, toastLabel.Visible = 0, CREAM, 50, false
round(toastLabel, 12)
edge(toastLabel, INK, 3)
local toastId = 0
local function toast(message: string)
	toastId += 1
	local mine = toastId
	toastLabel.Text, toastLabel.Visible = message, true
	task.delay(2.2, function()
		if mine == toastId then
			toastLabel.Visible = false
		end
	end)
end

-- Верхняя строка -----------------------------------------------------------------------
local header = new("Frame", page, { Size = UDim2.fromOffset(960, 60), BackgroundTransparency = 1 })
local function selectTab(name: string)
	if busy then
		return
	end
	tab = name
	Sounds.menu(true)
	refresh()
end
for i, info in { { "chests", "Сундуки" }, { "pets", "Питомцы" }, { "skins", "Машины" }, { "season", "Сезон" }, { "quests", "Задания" }, { "shop", "Магазин" } } do
	tabs[info[1]] = button(header, 12 + (i - 1) * 87, 10, 83, 42, info[2], 13, SLATE, function()
		selectTab(info[1])
	end)
end
-- На телефоне окно уменьшается, поэтому вкладки делаем выше: по ним легче попасть пальцем.
local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
if phone then
	for _, b in tabs do
		b.Position, b.Size = UDim2.fromOffset(b.Position.X.Offset, 2), UDim2.fromOffset(b.Size.X.Offset, 60)
	end
end
local function chip(x: number, w: number): TextLabel
	local f = frame(header, x, 12, w, 38, INK, 19)
	f.BackgroundTransparency = 0.1
	local label = text(f, 38, 0, w - 46, 38, "", 18, CREAM, Enum.Font.GothamBlack)
	label.TextXAlignment = Enum.TextXAlignment.Left
	return label
end
local coinLabel = chip(536, 122)
coin(coinLabel.Parent, 9, 8, 22)
local freeLabel = chip(666, 82)
text(freeLabel.Parent, 6, 0, 30, 38, "🎁", 20)
local keyLabel = chip(756, 82)
text(keyLabel.Parent, 6, 0, 30, 38, "🔑", 20)
local closeButton = button(header, if phone then 878 else 896, if phone then 2 else 10, if phone then 64 else 46, if phone then 60 else 42, "X", 22, rgb(255, 105, 125), function()
	UiPets.hide()
end)

-- Вкладка «Сундуки» ---------------------------------------------------------------------
local chestsPanel = new("Frame", page, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
panels.chests = chestsPanel
local chestName = text(chestsPanel, 230, 60, 500, 38, "", 30, CREAM, Enum.Font.GothamBlack)
new("UIStroke", chestName, { Color = INK, Thickness = 3 })
local pityLabel = text(chestsPanel, 230, 96, 500, 22, "", 15, CREAM)
new("UIStroke", pityLabel, { Color = INK, Thickness = 2 })
local cardsRow = frame(chestsPanel, 20, 330, 920, 126, INK, 16)
cardsRow.BackgroundTransparency = 0.25
local cards: { Instance } = {}
local cardOdds: { { label: TextLabel, id: string } } = {}
local cardsFor = ""
local spinButtons: { [string]: TextButton } = {}

local function currentChest(): Pets.Chest
	return Pets.chests[chestIndex]
end

local function allowed(chest: Pets.Chest): boolean
	return chest.coins ~= nil or (PetData.view ~= nil and PetData.view.paid)
end

local function turnChest(step: number)
	if busy then
		return
	end
	repeat
		chestIndex = (chestIndex - 1 + step) % #Pets.chests + 1
	until allowed(currentChest())
	Sounds.menu(step > 0)
	PetRoom.chest(currentChest().id)
	refresh()
end
button(chestsPanel, 40, 190, 58, 66, "‹", 44, BLUE, function() turnChest(-1) end)
button(chestsPanel, 862, 190, 58, 66, "›", 44, BLUE, function() turnChest(1) end)

local function percent(value: number): string
	return (if value >= 10 then string.format("%.1f", value) else string.format("%.2f", value)):gsub("%.?0+$", "") .. "%"
end

-- Что лежит в сундуке. Шанс каждого питомца написан прямо под ним, до покупки: этого требуют правила Roblox.
local function drawCards(chest: Pets.Chest)
	if cardsFor ~= chest.id then
		cardsFor = chest.id
		for _, card in cards do
			card:Destroy()
		end
		table.clear(cards)
		table.clear(cardOdds)
		local n = #chest.pets
		local w = math.min(84, (900 - (n - 1) * 6) / n)
		local left = (920 - n * w - (n - 1) * 6) / 2
		for i, id in chest.pets do
			local pet = Pets.byId[id]
			local card = frame(cardsRow, left + (i - 1) * (w + 6), 9, w, 108, NIGHT, 10)
			edge(card, COLORS[pet.rarity], 3)
			soon(card, function()
				local view = window(card, id).gui
				view.Size = UDim2.new(1, 0, 0, 80)
				return view
			end)
			local odds = text(card, 0, 82, w, 22, "", if w > 70 then 15 else 13, COLORS[pet.rarity]:Lerp(CREAM, 0.35), Enum.Font.GothamBlack)
			table.insert(cards, card)
			table.insert(cardOdds, { label = odds, id = id })
		end
	end
	local view = PetData.view
	local sure = view ~= nil and PetRules.sure(view, chest)
	for _, entry in cardOdds do
		entry.label.Text = percent(Pets.chance(chest, entry.id, sure))
	end
	local left = chest.pity - (if view then view.pity[chest.id] or 0 else 0)
	pityLabel.Text = if left <= 1 then "Сейчас легендарный точно!" else `Легендарный точно не позже, чем через {left} открытий`
end

-- Лента: карточки едут справа налево и плавно останавливаются под стрелкой ---------------
local strip = new("Frame", page, { Position = UDim2.fromOffset(0, 176), Size = UDim2.fromOffset(960, 188), BackgroundColor3 = INK, BackgroundTransparency = 0.12, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 20 })
for _, y in { 0, 182 } do
	new("Frame", strip, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(960, 6), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 24 })
end
local belt = new("Frame", strip, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
new("Frame", belt, { Position = UDim2.fromOffset(411, 14), Size = UDim2.fromOffset(138, 128), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 0 }) -- заслонка
for _, side in { 0, 1 } do -- края уходят в тень
	local shade = new("Frame", strip, { AnchorPoint = V2(side, 0), Position = UDim2.fromScale(side, 0), Size = UDim2.new(0, 230, 1, 0), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 22 })
	new("UIGradient", shade, { Rotation = side * 180, Transparency = NumberSequence.new(0, 1) })
end
local needle = new("Frame", strip, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0, 5, 1, 0), BackgroundColor3 = MINT, BorderSizePixel = 0, ZIndex = 25 })
for _, y in { 0, 1 } do
	new("Frame", needle, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromOffset(26, 26), Rotation = 45, BackgroundColor3 = MINT, BorderSizePixel = 0, ZIndex = 25 })
end
local PITCH, WIDTH, SLOTS = 146, 134, 9
local WIN = 42 -- какая по счёту карточка выигрывает
type Slot = { frame: Frame, stroke: UIStroke, scale: UIScale, name: TextLabel, index: number, view: Window?, id: string }
local slots: { Slot } = {}
for i = 1, SLOTS do
	local f = frame(belt, 0, 16, WIDTH, 156, NIGHT, 14)
	f.AnchorPoint = V2(0.5, 0)
	slots[i] = {
		frame = f, stroke = edge(f, GREY, 4), scale = new("UIScale", f, {}), index = -1, view = nil, id = "",
		name = text(f, 4, 122, WIDTH - 8, 30, "", 13, CREAM),
	}
end
-- Готовые окошки, чтобы не собирать модель заново на каждой карточке.
local pool: { [string]: { Window } } = {}
local poolFor = "" -- для какого сундука они собраны
local function take(id: string): Window
	local list = pool[id]
	local w = (if list then table.remove(list) else nil) or window(belt, id)
	w.gui.ZIndex, w.gui.Position = 1, UDim2.new()
	return w
end
-- Свободные окошки лежат под тёмной заслонкой: так Roblox держит их нарисованными и карточка не бывает пустой.
local function give(id: string, w: Window)
	w.gui.Size, w.gui.Position, w.gui.ZIndex = UDim2.fromOffset(WIDTH, 124), UDim2.fromOffset(413, 16), -1
	w.gui.Parent = belt
	pool[id] = pool[id] or {}
	table.insert(pool[id], w)
end
local function clearPool()
	for _, slot in slots do
		if slot.view then
			slot.view.gui:Destroy()
			slot.view, slot.index, slot.id = nil, -1, ""
		end
	end
	for _, list in pool do
		for _, w in list do
			w.gui:Destroy()
		end
	end
	table.clear(pool)
	poolFor = ""
end

-- Заранее собрать столько окошек, сколько карточек может стоять на экране.
local function warm(chest: Pets.Chest)
	if poolFor ~= chest.id then
		clearPool()
		poolFor = chest.id
	end
	local made = 0
	for _, id in chest.pets do
		local want = math.min(math.ceil(Pets.chance(chest, id) / 100 * SLOTS) + 1, 4)
		for _ = #(pool[id] or {}) + 1, want do
			if poolFor ~= chest.id then
				return
			end
			give(id, window(nil, id))
			made += 1
			if made % 3 == 0 then
				RunService.RenderStepped:Wait()
			end
		end
	end
end

local skipped = false
local function spin(chest: Pets.Chest, winner: string)
	local line = {}
	-- Соседние карточки выпадают с теми же шансами, что и в сундуке: «почти выпало» мы не подстраиваем.
	for i = 0, WIN + 6 do
		line[i] = if i == WIN then winner else PetRules.roll(chest, math.random(), false)
	end
	local color = COLORS[Pets.byId[winner].rarity]
	local legend = Pets.byId[winner].rarity == "legendary"
	local time = if legend then 6.4 else 5
	local rest = (math.random() - 0.5) * 0.5 -- останавливается не ровно посередине
	strip.Visible, skipped = true, false
	belt.Position = UDim2.new()
	strip.Size, strip.Position = UDim2.fromOffset(960, 0), UDim2.fromOffset(0, 270)
	TweenService:Create(strip, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(960, 188), Position = UDim2.fromOffset(0, 176) }):Play()
	local t, last = -0.5, -1 -- лента успевает раскрыться, потом едет
	while true do
		t += RunService.RenderStepped:Wait()
		if skipped then
			t = math.max(t, time)
		end
		local k = math.clamp(t / time, 0, 1)
		local s = 4 + (WIN - 4 + rest) * (1 - (1 - k) ^ 4)
		if t > time then -- доводка точно на середину карточки
			local settle = math.min((t - time) / 0.35, 1)
			s = WIN + rest * (1 - settle) ^ 2
		end
		local middle = math.floor(s + 0.5)
		if middle ~= last then
			last = middle
			PetSounds.tick(k)
			needle.Size = UDim2.new(0, 11, 1, 0)
		end
		needle.Size = needle.Size:Lerp(UDim2.new(0, 5, 1, 0), 0.2)
		for i = middle - 4, middle + 4 do
			local slot = slots[i % SLOTS + 1]
			local id = line[i]
			if id and slot.index ~= i then
				slot.index = i
				if slot.view then
					give(slot.id, slot.view)
				end
				local w = take(id)
				w.gui.Size = UDim2.new(1, 0, 0, 124)
				w.gui.Parent = slot.frame
				slot.view, slot.id = w, id
				slot.name.Text = Pets.byId[id].name
				slot.stroke.Color = COLORS[Pets.byId[id].rarity]
			end
			slot.frame.Visible = id ~= nil
			local far = math.abs(i - s)
			slot.frame.Position = UDim2.fromOffset(480 + (i - s) * PITCH, 16)
			slot.scale.Scale = 1.06 - math.min(far, 3) * 0.07
			slot.frame.BackgroundColor3 = NIGHT:Lerp(COLORS[Pets.byId[slot.id].rarity], math.max(0.4 - far * 0.3, 0.08))
		end
		-- Легендарный чувствуется заранее: в самом конце лента дрожит.
		if legend and k > 0.82 and not skipped then
			belt.Position = UDim2.fromOffset(math.sin(t * 70) * 4, math.cos(t * 61) * 3)
		end
		if t > time + 0.75 then
			break
		end
	end
	-- Выигравшая карточка вырастает, остальные разлетаются.
	PetSounds.play("coins", 0.7)
	local best = slots[WIN % SLOTS + 1]
	for _, slot in slots do
		if slot ~= best then
			local side = if slot.index < WIN then -1 else 1
			TweenService:Create(slot.frame, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(480 + side * 900, 16) }):Play()
		end
	end
	TweenService:Create(best.scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1.16 }):Play()
	flash.BackgroundColor3 = color
	task.wait(if skipped then 0.15 else 0.5)
	TweenService:Create(strip, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.fromOffset(960, 0), Position = UDim2.fromOffset(0, 270) }):Play()
	task.wait(0.22)
	strip.Visible = false
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
end

-- Итог: имя, редкость и кнопки ------------------------------------------------------------
local result = new("Frame", page, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 30 })
local resultRarity = text(result, 230, 356, 500, 26, "", 20, CREAM, Enum.Font.GothamBlack)
local resultName = text(result, 130, 380, 700, 52, "", 42, CREAM, Enum.Font.GothamBlack)
local resultInfo = text(result, 230, 430, 500, 26, "", 18, CREAM)
for _, label in { resultRarity, resultName, resultInfo } do
	new("UIStroke", label, { Color = INK, Thickness = 3 })
end
local resultScale = new("UIScale", resultName, {})
local lastPay, lastPet = "free", ""
local openChest: (pay: string) -> ()
local againButton, wearButton
local function leaveResult()
	result.Visible, busy = false, false
	header.Visible = true
	PetSounds.stop()
	PetRoom.chest(currentChest().id)
	refresh()
end
againButton = button(result, 222, 466, 166, 54, "Ещё раз", 20, MINT, function()
	leaveResult()
	openChest(lastPay)
end)
wearButton = button(result, 397, 466, 166, 54, "Взять", 20, GOLD, function()
	if PetData.view and not table.find(PetData.view.worn, lastPet) then
		PetData.ask("wear", lastPet)
	end
	leaveResult()
end)
button(result, 572, 466, 166, 54, "Дальше", 20, BLUE, leaveResult)
local skipHint = text(page, 330, 508, 300, 24, "Нажми, чтобы пропустить", 14, CREAM)
skipHint.Visible = false

local function canPay(chest: Pets.Chest, pay: string): boolean
	local view = PetData.view
	if not view then
		return false
	elseif pay == "free" then
		return chest.free and view.free > 0
	elseif pay == "coins" then
		return chest.coins ~= nil and view.coins >= chest.coins
	end
	return pay == "keys" and view.paid and view.keys >= chest.keys
end

local function showResult(id: string, isNew: boolean, level: number)
	local pet = Pets.byId[id]
	lastPet = id
	local color = COLORS[pet.rarity]
	resultRarity.Text, resultRarity.TextColor3 = Pets.RARITY_NAME[pet.rarity], color
	if pet.rarity == "legendary" then
		resultRarity.Text = "⭐ ЛЕГЕНДАРНЫЙ ⭐"
	end
	resultName.Text = pet.name
	local bonus = Pets.bonus(id, level)
	resultInfo.Text = (if isNew then "Новый!" else `Уровень {level}`) .. (if bonus > 0 then `  +{bonus}% монет` else "")
	resultScale.Scale = 0.2
	TweenService:Create(resultScale, TweenInfo.new(0.5, Enum.EasingStyle.Elastic), { Scale = 1 }):Play()
	enable(againButton, canPay(currentChest(), lastPay), MINT)
	wearButton.Text = if PetData.view and table.find(PetData.view.worn, id) then "Едет с тобой" else "Взять с собой"
	wearButton.TextSize = 17
	result.Visible = true
end

-- Появление в комнате, потом итог.
local function present(id: string, isNew: boolean, level: number)
	PetRoom.reveal(id)
	skipHint.Visible = true
	while not PetRoom.done and UiPets.open do
		RunService.RenderStepped:Wait()
	end
	skipHint.Visible = false
	if UiPets.open then
		showResult(id, isNew, level)
	end
end

openChest = function(pay: string)
	if busy then
		return
	end
	local chest = currentChest()
	if not canPay(chest, pay) then
		if pay == "keys" and PetData.view and PetData.view.paid then
			selectTab("shop") -- ключи продаются в магазине
		end
		return
	end
	busy, lastPay = true, pay
	strip.Visible, strip.Size = true, UDim2.fromOffset(960, 0)
	task.spawn(warm, chest)
	local got = PetData.ask("open", chest.id, pay)
	if not got or got.error or not UiPets.open then
		busy, strip.Visible = false, false
		if UiPets.open then
			toast(if got and got.error then got.error else "Нет связи, попробуй ещё раз")
		end
		return
	end
	chestsPanel.Visible, header.Visible = false, false
	skipHint.Visible = true
	spin(chest, got.pet)
	present(got.pet, got.new, got.level)
end
spinButtons.free = button(chestsPanel, 158, 468, 206, 56, "", 19, MINT, function() openChest("free") end)
spinButtons.coins = button(chestsPanel, 377, 468, 206, 56, "", 19, GOLD, function() openChest("coins") end)
spinButtons.keys = button(chestsPanel, 596, 468, 206, 56, "", 19, ORANGE, function() openChest("keys") end)

local function clockText(seconds: number): string
	local left = math.max(math.ceil(seconds), 0)
	return string.format("%d:%02d", left // 60, left % 60)
end
local freeSince, freeLeft = 0, 0 -- когда пришло время до бесплатного спина и сколько оставалось

local function refreshButtons()
	local view, chest = PetData.view, currentChest()
	if not view then
		for _, b in spinButtons do
			b.Text = "Загрузка…"
			enable(b, false, MINT)
		end
		return
	end
	local places = {}
	if chest.free then
		table.insert(places, spinButtons.free)
	end
	if chest.coins then
		table.insert(places, spinButtons.coins)
	end
	if view.paid then
		table.insert(places, spinButtons.keys)
	end
	for _, b in spinButtons do
		b.Visible = table.find(places, b) ~= nil
	end
	for i, b in places do
		b.Position = UDim2.fromOffset(480 - #places * 219 / 2 + (i - 1) * 219 + 6, 468)
	end
	spinButtons.free.Text = if view.free > 0 then `Бесплатно: {view.free}` else "Бесплатно через\n" .. clockText(freeLeft - (os.clock() - freeSince))
	enable(spinButtons.free, view.free > 0, MINT)
	if chest.coins then
		spinButtons.coins.Text = `{chest.coins} монет`
		enable(spinButtons.coins, view.coins >= chest.coins, GOLD)
	end
	spinButtons.keys.Text = if view.keys >= chest.keys then `🔑 {chest.keys}` else `🔑 {chest.keys}\nКупить ключи`
	enable(spinButtons.keys, true, ORANGE)
end

-- Вкладка «Питомцы» -----------------------------------------------------------------------
local petsPanel = frame(page, 16, 66, 928, 462, INK, 18)
petsPanel.BackgroundTransparency = 0.08
panels.pets = petsPanel
local countLabel = text(petsPanel, 16, 8, 182, 28, "", 18, CREAM, Enum.Font.GothamBlack)
countLabel.TextXAlignment = Enum.TextXAlignment.Left
local list = new("ScrollingFrame", petsPanel, { Position = UDim2.fromOffset(12, 40), Size = UDim2.fromOffset(596, 412), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, CanvasSize = UDim2.new() })
-- Наборы карт: сколько собрано. Нажал: узнал награду.
local setChips: { [string]: { button: TextButton, stroke: UIStroke } } = {}
for i, set in Collections.sets do
	local b = new("TextButton", petsPanel, { Position = UDim2.fromOffset(200 + (i - 1) * 59, 3), Size = UDim2.fromOffset(55, 35), BackgroundColor3 = NIGHT, TextColor3 = CREAM, TextSize = 13, Font = Enum.Font.GothamBlack, Text = "", BorderSizePixel = 0 })
	round(b, 10)
	setChips[set.id] = { button = b, stroke = edge(b, SLATE, 2) }
	b.Activated:Connect(function()
		toast(`Все 10: след «{set.name}» и знак {set.badge}`)
	end)
end
type Cell = { button: TextButton, stroke: UIStroke, level: TextLabel, badge: TextLabel, view: Window?, owned: boolean? }
local cells: { [string]: Cell } = {}
local chosen = "boltik"
local side = frame(petsPanel, 622, 12, 294, 438, NIGHT, 16)
local sideView: Window? = nil
local sideShown = ""
local sideBox = new("Frame", side, { Position = UDim2.fromOffset(22, 6), Size = UDim2.fromOffset(250, 200), BackgroundTransparency = 1 })
local sideName = text(side, 8, 204, 278, 30, "", 21, CREAM, Enum.Font.GothamBlack)
local sideInfo = text(side, 8, 234, 278, 46, "", 15, CREAM)
local sideWear = button(side, 47, 288, 200, 46, "", 17, MINT, function()
	local view = PetData.view
	if view and view.pets[chosen] then
		PetSounds.voice(chosen)
		PetData.ask("wear", chosen)
	end
end)
text(side, 8, 344, 278, 20, "След за машиной", 14, GREY)
local trailRow = new("ScrollingFrame", side, { Position = UDim2.fromOffset(8, 364), Size = UDim2.fromOffset(280, 70), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new() })
local trailButtons: { [string]: { button: TextButton, stroke: UIStroke } } = {}

local function colorsOf(id: string): ColorSequence
	local points, trail = {}, Shop.trails[id]
	for i, c in trail do
		points[i] = ColorSequenceKeypoint.new((i - 1) / (#trail - 1), rgb(c[1], c[2], c[3]))
	end
	return ColorSequence.new(points)
end
UiPets.trailColors = colorsOf

local mapName = {}
for _, chest in Pets.chests do
	mapName[chest.id] = chest.name
end

local ordered = table.clone(Pets.list) -- сначала питомцы карт, особые в конце
table.sort(ordered, function(a, b)
	local sa, sb = a.rarity == "shop", b.rarity == "shop"
	if sa ~= sb then
		return sb
	end
	return (table.find(Pets.list, a) or 0) < (table.find(Pets.list, b) or 0)
end)
local function makeCells()
	local size, gap = 90, 7
	for i, pet in ordered do
		if cells[pet.id] then
			continue
		end
		local b = new("TextButton", list, { Position = UDim2.fromOffset(4 + (i - 1) % 6 * (size + gap), 4 + (i - 1) // 6 * (size + 14 + gap)), Size = UDim2.fromOffset(size, size + 12), BackgroundColor3 = NIGHT, Text = "", BorderSizePixel = 0 })
		round(b, 12)
		cells[pet.id] = {
			button = b, stroke = edge(b, COLORS[pet.rarity], 2),
			level = text(b, 0, size - 10, size, 20, "", 13, CREAM, Enum.Font.GothamBlack),
			badge = text(b, size - 26, 2, 24, 24, "✅", 16, MINT, Enum.Font.GothamBlack),
		}
		b.Activated:Connect(function()
			chosen = pet.id
			Sounds.menu(true)
			refresh()
		end)
	end
	list.CanvasSize = UDim2.fromOffset(0, math.ceil(#ordered / 6) * (size + 14 + gap) + 8)
end

local building = false
local function drawViews() -- модели появляются по нескольку за кадр, чтобы окно не дёргалось
	if building then
		return
	end
	building = true
	task.spawn(function()
		local made = 0
		for _, pet in ordered do
			local cell, view = cells[pet.id], PetData.view
			local owned = view ~= nil and view.pets[pet.id] ~= nil
			if cell.owned ~= owned then
				cell.owned = owned
				if cell.view then
					cell.view.gui:Destroy()
				end
				local w = window(cell.button, pet.id, not owned)
				w.gui.Size, w.gui.Position = UDim2.new(1, -8, 0, 76), UDim2.fromOffset(4, 4)
				cell.view = w
				made += 1
				if made % 4 == 0 then
					RunService.RenderStepped:Wait()
				end
			end
		end
		building = false
	end)
end

local function refreshPets()
	local view = PetData.view
	makeCells()
	drawViews()
	local owned = 0
	for _, pet in ordered do
		local cell = cells[pet.id]
		local level = if view then view.pets[pet.id] else nil
		owned += if level then 1 else 0
		cell.level.Text = if level then `Ур. {level}` else ""
		cell.badge.Visible = view ~= nil and table.find(view.worn, pet.id) ~= nil
		cell.stroke.Thickness = if pet.id == chosen then 5 else 2
		cell.button.BackgroundColor3 = if level then NIGHT:Lerp(COLORS[pet.rarity], 0.22) else NIGHT
	end
	countLabel.Text = `Собрано {owned} из {#ordered}`
	for _, set in Collections.sets do
		local have, all = Collections.count(if view then view.pets else {}, set.id)
		local chip = setChips[set.id]
		chip.button.Text = `{set.badge} {have}/{all}`
		chip.stroke.Color = if have >= all then GOLD else SLATE
	end
	local pet = Pets.byId[chosen]
	local level = if view then view.pets[chosen] else nil
	local key = chosen .. (if level then "+" else "-")
	if sideShown ~= key then
		sideShown = key
		if sideView then
			sideView.gui:Destroy()
		end
		sideView = window(sideBox, chosen, level == nil)
	end
	sideName.Text = if level then pet.name else "???"
	local bonus = Pets.bonus(chosen, level or 1)
	sideInfo.Text = Pets.RARITY_NAME[pet.rarity] .. (if bonus > 0 then `, +{bonus}% монет` else "")
		.. "\n" .. (if level then `Уровень {level} из {Pets.MAX_LEVEL}` elseif pet.rarity == "shop" then "Есть в магазине" else `Сундук: {mapName[pet.map]}`)
	local worn = view ~= nil and table.find(view.worn, chosen) ~= nil
	sideWear.Text = if not level then "Ещё не найден" elseif worn then "Оставить дома" else "Взять с собой"
	enable(sideWear, level ~= nil, if worn then ORANGE else MINT)
	-- Следы, которые уже есть
	local x = 0
	for id, _ in Shop.trails do
		local has = view ~= nil and view.trails[id] == true
		local entry = trailButtons[id]
		if has and not entry then
			local b = new("TextButton", trailRow, { Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", BorderSizePixel = 0 })
			round(b, 15)
			new("UIGradient", b, { Color = colorsOf(id), Rotation = 45 })
			entry = { button = b, stroke = edge(b, INK, 3) }
			trailButtons[id] = entry
			b.Activated:Connect(function()
				PetData.ask("trail", id)
			end)
		end
		if entry then
			entry.button.Visible = has
			entry.button.Position = UDim2.fromOffset(4 + x % 7 * 38, 3 + x // 7 * 36)
			entry.stroke.Color = if view.trail == id then MINT else INK
			x += if has then 1 else 0
		end
	end
	trailRow.CanvasSize = UDim2.fromOffset(0, math.ceil(x / 7) * 36)
end

-- Примерка: одна поездка на вещи, которой ещё нет. Видит только сам игрок, сервер о ней не знает.
local me = Players.LocalPlayer
function UiPets.try(what: { skin: string?, pet: string?, trail: string? })
	me:SetAttribute("TrySkin", what.skin)
	me:SetAttribute("TryPets", what.pet)
	me:SetAttribute("TryTrail", what.trail)
	UiPets.hide()
end
function UiPets.endTry()
	for _, name in { "TrySkin", "TryPets", "TryTrail" } do
		me:SetAttribute(name, nil)
	end
end

-- Вкладка «Машины» -------------------------------------------------------------------------
local function carWindow(parent: Instance, id: string, dark: boolean?): (ViewportFrame, SkinModel.Car)
	local v = new("ViewportFrame", parent, {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = rgb(190, 190, 205), LightColor = rgb(255, 250, 240), LightDirection = Vector3.new(0.5, -1, 1),
	})
	local car = SkinModel.new(id, 1, dark)
	SkinModel.pose(car, CFrame.Angles(0, -0.6, 0), 0.4, 0)
	car.body.model.Parent = v
	v.CurrentCamera = new("Camera", v, { FieldOfView = 34, CFrame = CFrame.lookAt(Vector3.new(0, 9.5, -15.5), Vector3.new(0, 1.7, 0)) })
	return v, car
end

local skinsPanel = frame(page, 16, 66, 928, 462, INK, 18)
skinsPanel.BackgroundTransparency = 0.08
panels.skins = skinsPanel
local garage = new("ScrollingFrame", skinsPanel, { Size = UDim2.fromOffset(616, 462), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, CanvasSize = UDim2.fromOffset(0, math.ceil(#Skins.list / 4) * 148 + 80) })
UiGarage.build(page, { frame = frame, text = text, button = button })
button(garage, 14, 12, 592, 52, "Мой гараж и гаражи друзей", 20, GOLD, function()
	Sounds.menu(true)
	UiGarage.show()
end)
type SkinCell = { button: TextButton, stroke: UIStroke, how: TextLabel, coin: Frame, tick: TextLabel }
local skinCells: { [string]: SkinCell } = {}
local chosenSkin = Skins.list[1].id
local skinSide = frame(skinsPanel, 622, 12, 294, 438, NIGHT, 16)
local skinBox = new("Frame", skinSide, { Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(270, 226), BackgroundTransparency = 1 })
local skinName = text(skinSide, 8, 240, 278, 32, "", 23, CREAM, Enum.Font.GothamBlack)
local skinInfo = text(skinSide, 8, 274, 278, 44, "", 15, CREAM)
local skinShown, skinCar = "", nil :: SkinModel.Car?
local skinItem: { [string]: Shop.Item } = {}
for _, item in Shop.items do
	for _, id in item.skins or {} do
		skinItem[id] = item
	end
end
local skinButton = button(skinSide, 37, 332, 220, 54, "", 18, MINT, function()
	local view, item = PetData.view, skinItem[chosenSkin]
	if not view then
		return
	elseif Skins.byId[chosenSkin].season and not view.skins[chosenSkin] then
		selectTab("season")
		return
	elseif item and not view.skins[chosenSkin] then
		PetData.buy(item)
		return
	end
	local answer = PetData.ask("skin", chosenSkin)
	if answer and answer.error then
		toast(answer.error)
	else
		PetSounds.play("coins", 0.5)
	end
end)
local skinTry = button(skinSide, 37, 392, 220, 36, "Примерить: 1 поездка", 15, BLUE, function()
	UiPets.try({ skin = chosenSkin })
end)

local function refreshSkins()
	local view = PetData.view
	local total = if view then Stars.total(view.maps) else 0
	for i, skin in Skins.list do
		local cell = skinCells[skin.id]
		if not cell then
			local b = new("TextButton", garage, { Position = UDim2.fromOffset(14 + (i - 1) % 4 * 150, 76 + (i - 1) // 4 * 148), Size = UDim2.fromOffset(142, 140), BackgroundColor3 = NIGHT, Text = "", BorderSizePixel = 0 })
			round(b, 14)
			soon(b, function()
				local v = carWindow(b, skin.id)
				v.Size = UDim2.new(1, 0, 0, 108)
				return v
			end)
			local mark = frame(b, 28, 113, 20, 20, GOLD, 10)
			edge(mark, rgb(214, 140, 40), 2)
			cell = {
				button = b, stroke = edge(b, SLATE, 2), coin = mark,
				how = text(b, 0, 108, 142, 30, "", 16, CREAM, Enum.Font.GothamBlack),
				tick = text(b, 112, 4, 26, 26, "✅", 18),
			}
			skinCells[skin.id] = cell
			b.Activated:Connect(function()
				chosenSkin = skin.id
				Sounds.menu(true)
				refresh()
			end)
		end
		local owned = view ~= nil and view.skins[skin.id] == true
		local item = skinItem[skin.id]
		cell.coin.Visible = not owned and skin.coins ~= nil
		cell.how.Position = UDim2.fromOffset(if cell.coin.Visible then 12 else 0, 108)
		cell.how.Text = if owned then "Твоя" elseif skin.coins then tostring(skin.coins) elseif skin.stars then `★ {math.min(total, skin.stars)}/{skin.stars}` elseif skin.season then "Сезон" elseif PetData.offered(item) then `{PetData.prices[item.key] or item.price} Robux` else "Скоро"
		cell.how.TextColor3 = if owned then MINT elseif skin.stars then GOLD else CREAM
		cell.tick.Visible = view ~= nil and view.skin == skin.id
		cell.stroke.Color = if skin.id == chosenSkin then MINT else SLATE
		cell.stroke.Thickness = if skin.id == chosenSkin then 4 else 2
		cell.button.BackgroundColor3 = if owned then NIGHT:Lerp(MINT, 0.16) else NIGHT
	end
	if skinShown ~= chosenSkin then
		skinShown = chosenSkin
		skinBox:ClearAllChildren()
		local _, car = carWindow(skinBox, chosenSkin)
		skinCar = car
	end
	local skin, item = Skins.byId[chosenSkin], skinItem[chosenSkin]
	local owned, worn = view ~= nil and view.skins[skin.id] == true, view ~= nil and view.skin == skin.id
	skinName.Text = skin.name
	local can = view ~= nil
	if owned then
		skinInfo.Text = if worn then "Ты едешь на ней" else "Стоит в гараже"
		skinButton.Text = if worn then "Снять" else "Поехали!"
	elseif skin.season then
		skinInfo.Text = "Награда сезонного пути"
		skinButton.Text = "Открыть путь"
	elseif skin.stars then
		skinInfo.Text = `Откроется за звёзды смен.\nУ тебя {total} из {skin.stars}`
		skinButton.Text = if total >= skin.stars then "Забрать" else `Нужно ★ {skin.stars}`
		can = total >= skin.stars
	elseif skin.coins then
		skinInfo.Text = "Покупается за монеты.\nИх дают за доставки и задания"
		skinButton.Text = `{skin.coins} монет`
		can = view ~= nil and view.coins >= skin.coins
	else
		can = PetData.offered(item)
		skinInfo.Text = item.about
		skinButton.Text = if not can then "Скоро" elseif item.id == 0 then `Тест ({item.price} R$)` else `{PetData.prices[item.key] or item.price} Robux`
	end
	enable(skinButton, can, if worn then ORANGE else MINT)
	skinTry.Visible = not owned
end

-- Вкладка «Сезон»: тридцать ступеней, сверху бесплатные награды, снизу золотые ------------------
local seasonPanel = frame(page, 16, 66, 928, 462, INK, 18)
seasonPanel.BackgroundTransparency = 0.08
panels.season = seasonPanel
text(seasonPanel, 20, 10, 420, 34, Season.NAME, 25, CREAM, Enum.Font.GothamBlack).TextXAlignment = Enum.TextXAlignment.Left
local seasonLevel = text(seasonPanel, 560, 10, 348, 34, "", 18, GOLD, Enum.Font.GothamBlack)
seasonLevel.TextXAlignment = Enum.TextXAlignment.Right
local seasonTrack = frame(seasonPanel, 20, 50, 888, 16, NIGHT, 8)
local seasonFill = frame(seasonTrack, 0, 0, 10, 16, MINT, 8)
text(seasonPanel, 14, 122, 100, 40, "Всем", 17, MINT, Enum.Font.GothamBlack)
text(seasonPanel, 14, 278, 100, 40, "Золотая", 17, GOLD, Enum.Font.GothamBlack)
local STEP_W = 116
local road = new("ScrollingFrame", seasonPanel, { Position = UDim2.fromOffset(116, 76), Size = UDim2.fromOffset(796, 310), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.fromOffset(Season.STEPS * STEP_W + 8, 0) })
type StepCard = { frame: Frame, tick: TextLabel, gold: boolean, step: number }
local stepCards: { StepCard } = {}
local seasonItem: Shop.Item? = nil
for _, item in Shop.items do
	if item.season == Season.ID then
		seasonItem = item
	end
end
local function rewardCard(step: number, reward: Season.Reward, gold: boolean)
	local f = frame(road, 4 + (step - 1) * STEP_W, if gold then 164 else 0, STEP_W - 8, 126, NIGHT, 12)
	edge(f, if gold then GOLD else SLATE, 2)
	local name = ""
	if reward.coins then
		coin(f, 36, 28, 36)
		name = `{reward.coins} монет`
	elseif reward.spins then
		text(f, 0, 14, STEP_W - 8, 64, "🎁", 42)
		name = "+1 спин"
	elseif reward.sign then
		text(f, 0, 14, STEP_W - 8, 64, reward.sign, 42)
		name = "Знак у имени"
	elseif reward.trail then
		local bar = frame(f, 14, 36, STEP_W - 36, 22, Color3.new(1, 1, 1), 11)
		new("UIGradient", bar, { Color = colorsOf(reward.trail) })
		name = `След «{Shop.trailName[reward.trail]}»`
	elseif reward.skin then
		soon(f, function()
			local v = carWindow(f, reward.skin :: string)
			v.Size = UDim2.new(1, 0, 0, 90)
			return v
		end)
		name = Skins.byId[reward.skin].name
	end
	text(f, 3, 88, STEP_W - 14, 36, name, 13, CREAM, Enum.Font.GothamBlack)
	table.insert(stepCards, { frame = f, tick = text(f, STEP_W - 36, 2, 26, 26, "✅", 17), gold = gold, step = step })
end
local stepNumbers: { TextLabel } = {}
local function buildRoad()
	for step = 1, Season.STEPS do
		local x = 4 + (step - 1) * STEP_W
		frame(road, x - 4, 143, STEP_W, 5, SLATE, 2)
		local n = text(road, x + STEP_W / 2 - 18, 131, 28, 28, tostring(step), 14, INK, Enum.Font.GothamBlack)
		n.BackgroundTransparency = 0
		round(n, 14)
		stepNumbers[step] = n
		rewardCard(step, Season.free[step], false)
		if Season.gold[step] then
			rewardCard(step, Season.gold[step], true)
		end
	end
end
local goldButton = button(seasonPanel, 474, 396, 434, 52, "", 18, GOLD, function()
	if seasonItem and not busy then
		PetData.buy(seasonItem)
	end
end)
text(seasonPanel, 20, 396, 440, 52, "Опыт дают доставки и задания.\nТаймера нет, можно не спешить", 15, rgb(196, 206, 230)).TextXAlignment = Enum.TextXAlignment.Left

local function refreshSeason()
	local s = PetData.view and PetData.view.season
	if not s then
		return
	end
	if #stepCards == 0 then
		buildRoad()
	end
	local level = Season.level(s.xp)
	local inStep = if level >= Season.STEPS then Season.STEP else s.xp % Season.STEP
	seasonLevel.Text = if level >= Season.STEPS then "Путь пройден!" else `Ступень {level} · {inStep}/{Season.STEP}`
	seasonFill.Size = UDim2.fromScale(math.max(inStep / Season.STEP, 0.02), 1)
	for step, n in stepNumbers do
		n.BackgroundColor3 = if step <= level then MINT else GREY
	end
	for _, card in stepCards do
		card.tick.Visible = card.step <= (if card.gold then s.paid else s.free) and (s.gold or not card.gold)
		card.frame.BackgroundColor3 = if card.tick.Visible then NIGHT:Lerp(MINT, 0.22) elseif card.gold then NIGHT:Lerp(GOLD, 0.12) else NIGHT
	end
	local item = seasonItem
	goldButton.Visible = item ~= nil and (s.gold or PetData.offered(item))
	if item then
		goldButton.Text = if s.gold then "Золотая дорожка открыта" else `Открыть золотую · ` .. (if item.id == 0 then `тест ({item.price} R$)` else `{PetData.prices[item.key] or item.price} Robux`)
	end
	enable(goldButton, not s.gold, GOLD)
end

-- Вкладка «Магазин» ------------------------------------------------------------------------
local shopPanel = frame(page, 16, 66, 928, 462, INK, 18)
shopPanel.BackgroundTransparency = 0.08
panels.shop = shopPanel
local shelf = new("ScrollingFrame", shopPanel, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(908, 384), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, CanvasSize = UDim2.new() })
type Good = { frame: Frame, price: TextButton }
local goods: { [string]: Good } = {}
local emptyShop = text(shopPanel, 164, 150, 600, 60, "Магазин скоро откроется", 24, CREAM, Enum.Font.GothamBlack)
local ICON = { season1 = "🎿", vip = "👑", second = "🐾", starter = "🎒", thanks1 = "💗", thanks2 = "💖", thanks3 = "💝" }

-- Витрина: товар крупно, на машине игрока, крутится пальцем или мышью. Цена и состав видны до покупки.
local showcase = frame(page, 130, 66, 700, 462, INK, 18)
showcase.Visible, showcase.ZIndex, showcase.Active = false, 40, true -- Active: нажатия не проходят к товарам под окном
edge(showcase, CREAM, 3)
local showBox = new("Frame", showcase, { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(400, 430), BackgroundColor3 = NIGHT, BorderSizePixel = 0 })
round(showBox, 14)
local showName = text(showcase, 430, 24, 256, 60, "", 23, CREAM, Enum.Font.GothamBlack)
local showAbout = text(showcase, 430, 90, 256, 130, "", 16, rgb(214, 222, 240))
local shownItem: Shop.Item? = nil
type Exhibit = { car: SkinModel.Car?, pets: { PetModel.Body } }
local exhibit: Exhibit = { car = nil, pets = {} }
local showTurn, dragFrom, dragTurn = 0, nil :: number?, 0
local showBuy = button(showcase, 442, 244, 232, 56, "", 18, MINT, function()
	if shownItem then
		PetData.buy(shownItem)
	end
end)
local showTry = button(showcase, 442, 314, 232, 48, "Примерить: 1 поездка", 16, BLUE, function()
	local item = shownItem
	if item then
		showcase.Visible = false
		UiPets.try({ skin = if item.skins then item.skins[1] else nil, pet = if item.pets then item.pets[1] else nil, trail = if item.trails then item.trails[1] else nil })
	end
end)
local showBack = button(showcase, 442, 376, 232, 48, "Назад", 16, SLATE, function()
	showcase.Visible, shownItem = false, nil
end)
showBack.TextColor3 = CREAM

local function refreshShowcase()
	local item, view = shownItem, PetData.view
	if not item or not view then
		return
	end
	local owned, have, all = PetData.owned(item), Shop.has(item, view)
	showName.Text = item.name
	showAbout.Text = item.about
		.. (if item.week then "\nНабор этой недели. Потом он вернётся" else "")
		.. (if have > 0 and not owned then `\nУ тебя уже есть {have} из {all}` else "")
	showBuy.Text = if owned then "Уже твоё" elseif item.id == 0 then `Тест ({item.price} R$)` else `{PetData.prices[item.key] or item.price} Robux`
	enable(showBuy, not owned and PetData.offered(item), MINT)
	showTry.Visible = not owned
end

function UiPets.showcase(item: Shop.Item)
	local view = PetData.view
	if not view then
		return
	end
	shownItem = item
	showBox:ClearAllChildren()
	round(showBox, 14)
	exhibit = { car = nil, pets = {} }
	local v = new("ViewportFrame", showBox, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = rgb(190, 190, 205), LightColor = rgb(255, 250, 240), LightDirection = Vector3.new(0.5, -1, 1) })
	-- Чего нет в товаре, берём своё: видно, как всё смотрится вместе.
	local skin = if item.skins then item.skins[1] elseif SkinModel.has(view.skin) then view.skin elseif item.pets then nil else "duck"
	if skin then
		exhibit.car = SkinModel.new(skin)
		exhibit.car.body.model.Parent = v
	end
	for i, id in item.pets or (if item.skins or item.trails then { view.worn[1] } else {}) do
		if PetModel.has(id) and i <= 5 then
			local body = PetModel.new(id, 1.15)
			body.model.Parent = v
			table.insert(exhibit.pets, body)
		end
	end
	-- След в окошке рисуем полосками: настоящий там не работает.
	local trail = if item.trails then item.trails[1] elseif Shop.trails[view.trail] and exhibit.car then view.trail else nil
	if trail then
		local colors = Shop.trails[trail]
		for i = 0, 11 do
			local k = i / 11 * (#colors - 1)
			local a, b = colors[math.floor(k) + 1], colors[math.min(math.floor(k) + 2, #colors)]
			local p = new("Part", v, { Name = "Stripe", Anchored = true, Size = Vector3.new(3.2 * (1 - i / 16), 0.08, 0.72), Material = Enum.Material.Neon, Transparency = i / 14 })
			p.Color = rgb(a[1], a[2], a[3]):Lerp(rgb(b[1], b[2], b[3]), k % 1)
			p:SetAttribute("Back", 4 + i * 0.7)
		end
	end
	v.CurrentCamera = new("Camera", v, { FieldOfView = 40, CFrame = CFrame.lookAt(Vector3.new(0, 10, -17), Vector3.new(0, 1.4, 0)) })
	showTurn = -0.7
	showcase.Visible = true
	Pad.focus(showBack)
	refreshShowcase()
end

local function drawExhibit(dt: number)
	if not dragFrom then
		showTurn += dt * 0.5
	end
	local spin = CFrame.Angles(0, showTurn, 0)
	local now = os.clock()
	local alone = exhibit.car == nil
	if exhibit.car then
		SkinModel.pose(exhibit.car, spin, now, 0.5)
	end
	for i, pet in exhibit.pets do
		local spot = if alone then CFrame.Angles(0, (i - 1) * 2 * math.pi / #exhibit.pets, 0) * CFrame.new(0, 0, if #exhibit.pets > 1 then -4 else 0) else CFrame.new(5, 0, 1)
		PetModel.pose(pet, spin * spot, now + i, 0.4)
	end
	local v = showBox:FindFirstChildWhichIsA("ViewportFrame")
	for _, p in if v then v:GetChildren() else {} do
		if p.Name == "Stripe" then
			p.CFrame = spin * CFrame.new(0, 0.3, p:GetAttribute("Back"))
		end
	end
end
showBox.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragFrom, dragTurn = input.Position.X, showTurn
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragFrom and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		showTurn = dragTurn + (input.Position.X - dragFrom) * 0.012
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragFrom = nil
	end
end)

local function makeGood(item: Shop.Item): Good
	local color = if item.pets or item.skins then COLORS.shop elseif item.kind == "pass" then GOLD elseif item.keys then ORANGE else BLUE
	local f = frame(shelf, 0, 0, 288, 122, NIGHT:Lerp(color, 0.14), 14)
	edge(f, color, 3)
	local icon = frame(f, 8, 8, 84, 106, NIGHT, 12)
	if ICON[item.key] then
		text(icon, 0, 0, 84, 106, ICON[item.key], 50)
	elseif item.pets then
		soon(icon, function()
			return window(icon, item.pets[1]).gui
		end)
	elseif item.skins then
		soon(icon, function()
			return (carWindow(icon, item.skins[1]))
		end)
		if item.trails then
			local bar = frame(icon, 12, 84, 60, 12, Color3.new(1, 1, 1), 6)
			new("UIGradient", bar, { Color = colorsOf(item.trails[1]) })
		end
	elseif item.keys then
		text(icon, 0, 4, 84, 70, "🔑", 46)
		text(icon, 0, 70, 84, 30, `×{item.keys}`, 24, CREAM, Enum.Font.GothamBlack)
	elseif item.trails then
		for i, id in item.trails do
			local bar = frame(icon, 12, 53 - #item.trails * 11 + (i - 1) * 22, 60, 16, Color3.new(1, 1, 1), 8)
			new("UIGradient", bar, { Color = colorsOf(id) })
		end
	end
	local name = text(f, 100, 6, 182, 24, item.name, 17, CREAM, Enum.Font.GothamBlack)
	local about = text(f, 100, 30, 182, 40, item.about, 13, rgb(196, 206, 230), Enum.Font.GothamMedium)
	name.TextXAlignment, about.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left
	about.TextYAlignment = Enum.TextYAlignment.Top
	local price = button(f, 100, 72, 178, 44, "", 17, MINT, function()
		if not busy then
			PetData.buy(item)
		end
	end)
	-- Вещи можно рассмотреть: нажал на картинку, открылась витрина.
	if item.skins or item.pets or item.trails then
		local look = new("TextButton", icon, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5 })
		look.Activated:Connect(function()
			if not busy then
				UiPets.showcase(item)
			end
		end)
		text(icon, 54, 78, 28, 26, "🔍", 17).ZIndex = 4
	end
	return { frame = f, price = price }
end

local codeBox = new("TextBox", shopPanel, { Position = UDim2.fromOffset(16, 408), Size = UDim2.fromOffset(240, 42), BackgroundColor3 = NIGHT, TextColor3 = CREAM, PlaceholderText = "Промокод", PlaceholderColor3 = GREY, Text = "", TextSize = 18, Font = Enum.Font.GothamBold, ClearTextOnFocus = false })
round(codeBox, 12)
button(shopPanel, 266, 408, 120, 42, "Ввести", 17, MINT, function()
	if codeBox.Text ~= "" then
		local answer = PetData.ask("code", codeBox.Text)
		toast(if answer then answer.ok or answer.error else "Нет связи, попробуй ещё раз")
		codeBox.Text = ""
	end
end)
local oddsButton = button(shopPanel, 640, 408, 272, 42, "Шансы сундуков", 17, BLUE, function() selectTab("chests") end)

local function refreshShop()
	local n = 0
	refreshShowcase()
	local order = table.clone(Shop.items) -- набор недели первым
	for _, item in Shop.items do
		if item.week then
			table.remove(order, table.find(order, item) :: number)
			table.insert(order, 1, item)
		end
	end
	for _, item in order do
		local shown = PetData.offered(item)
		local good = goods[item.key]
		if shown and not good then
			good = makeGood(item)
			goods[item.key] = good
		end
		if good then
			good.frame.Visible = shown
			if shown then
				good.frame.Position = UDim2.fromOffset(4 + n % 3 * 298, 4 + n // 3 * 132)
				n += 1
				local owned = PetData.owned(item)
				good.price.Text = if owned then "Уже есть" elseif item.id == 0 then `Тест ({item.price} R$)` else `{PetData.prices[item.key] or item.price} Robux`
				enable(good.price, not owned, MINT)
			end
		end
	end
	shelf.CanvasSize = UDim2.fromOffset(0, math.ceil(n / 3) * 132 + 8)
	emptyShop.Visible = n == 0
	oddsButton.Visible = PetData.view ~= nil and PetData.view.paid
end

-- Вкладка «Задания» ------------------------------------------------------------------------
local questPanel = frame(page, 130, 76, 700, 430, INK, 18)
questPanel.BackgroundTransparency = 0.08
panels.quests = questPanel
text(questPanel, 20, 12, 660, 36, "Задания дня", 26, CREAM, Enum.Font.GothamBlack)
type Row = { frame: Frame, name: TextLabel, count: TextLabel, fill: Frame, coins: TextLabel, tick: TextLabel }
local questRows: { Row } = {}
for i = 1, 3 do
	local f = frame(questPanel, 20, 58 + (i - 1) * 92, 660, 82, NIGHT, 14)
	local track = frame(f, 18, 52, 440, 16, INK, 8)
	local name = text(f, 18, 8, 440, 38, "", 21, CREAM, Enum.Font.GothamBlack)
	name.TextXAlignment = Enum.TextXAlignment.Left
	coin(f, 560, 28, 26)
	questRows[i] = {
		frame = f, name = name, fill = frame(track, 0, 0, 440, 16, MINT, 8),
		count = text(f, 466, 44, 74, 30, "", 17, CREAM, Enum.Font.GothamBlack),
		coins = text(f, 590, 24, 60, 34, "", 20, GOLD, Enum.Font.GothamBlack),
		tick = text(f, 466, 6, 74, 36, "✅", 26),
	}
end
local allQuests = text(questPanel, 20, 340, 660, 34, "", 21, GOLD, Enum.Font.GothamBlack)
text(questPanel, 20, 380, 660, 28, "Награда приходит сама. Завтра будут новые", 16, rgb(196, 206, 230))

local function refreshQuests()
	local progress = PetData.view and PetData.view.quests
	if not progress then
		return
	end
	for i, quest in Quests.list(progress.day) do
		local row, done = questRows[i], progress.done[i]
		local ready = done >= quest.goal
		row.name.Text = quest.text
		row.count.Text = `{done}/{quest.goal}`
		row.coins.Text = tostring(quest.coins)
		row.fill.Size = UDim2.fromScale(done / quest.goal, 1)
		row.fill.Visible = done > 0
		row.tick.Visible = ready
		row.frame.BackgroundColor3 = if ready then NIGHT:Lerp(MINT, 0.22) else NIGHT
	end
	local count = Quests.complete(progress)
	allQuests.Text = if count == 3 then "Все три готовы! Спин уже твой 🎁" else `Все три: ещё +{Quests.SPINS} спин 🎁  ({count}/3)`
end

-- Всё вместе -------------------------------------------------------------------------------
refresh = function()
	if not UiPets.open then
		return
	end
	local view = PetData.view
	coinLabel.Text = if view then tostring(view.coins) else "…"
	freeLabel.Text = if view then tostring(view.free) else "…"
	keyLabel.Text = if view then tostring(view.keys) else "…"
	keyLabel.Parent.Visible = view ~= nil and view.paid
	for name, b in tabs do
		b.BackgroundColor3 = if name == tab then MINT else SLATE
		b.TextColor3 = if name == tab then INK else CREAM
	end
	if busy then
		return
	end
	for name, panel in panels do
		panel.Visible = name == tab
	end
	if tab == "chests" then
		if not allowed(currentChest()) then
			chestIndex = 1
			PetRoom.chest(currentChest().id)
		end
		chestName.Text = currentChest().name
		drawCards(currentChest())
		refreshButtons()
	elseif tab == "pets" then
		refreshPets()
	elseif tab == "skins" then
		refreshSkins()
	elseif tab == "season" then
		refreshSeason()
	elseif tab == "quests" then
		refreshQuests()
	else
		refreshShop()
	end
end

-- Кнопка с лапкой в игре и всплывающие монеты. ------------------------------------------------
local hud = new("ScreenGui", nil, { Name = "PetsHud", ResetOnSpawn = false, DisplayOrder = 7, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
local paw = new("TextButton", hud, { AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = GOLD, Text = "🐾", TextSize = 32, Visible = false })
round(paw, 18)
edge(paw, INK, 4)
local function badge(parent: Instance): TextLabel
	local b = new("TextLabel", parent, { Name = "Badge", AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = rgb(255, 80, 100), TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBlack, Visible = false, ZIndex = 5 })
	round(b, 12)
	return b
end
local badges = { badge(paw) }
-- Кнопка заданий под лапкой: сколько из трёх готово.
local todo = new("TextButton", hud, { Name = "Todo", AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 14, 0.5, 70), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = BLUE, Text = "", Visible = false })
round(todo, 18)
edge(todo, INK, 4)
text(todo, 0, 4, 60, 32, "📋", 26)
local todoCount = text(todo, 0, 34, 60, 22, "", 16, INK, Enum.Font.GothamBlack)
local function refreshBadges()
	local free = if PetData.view then PetData.view.free else 0
	for i = #badges, 1, -1 do
		if badges[i].Parent then
			badges[i].Visible = free > 0
			badges[i].Text = tostring(free)
		else
			table.remove(badges, i)
		end
	end
end
-- Красный кружок с числом бесплатных спинов на чужой кнопке (меню).
function UiPets.addBadge(parent: Instance)
	table.insert(badges, badge(parent))
	refreshBadges()
end

local pop: TextLabel? = nil
local function popCoins(amount: number)
	if pop then
		pop:Destroy()
	end
	local label = new("TextLabel", hud, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(300, 50), BackgroundTransparency = 1, Text = `+{amount} монет`, TextSize = 34, Font = Enum.Font.GothamBlack, TextColor3 = GOLD })
	new("UIStroke", label, { Color = INK, Thickness = 3 })
	pop = label
	TweenService:Create(label, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.3), { Position = UDim2.fromScale(0.5, 0.27), TextTransparency = 1 }):Play()
	task.delay(1.5, label.Destroy, label)
end

-- Плашка сверху: задание выполнено или набор собран. Играть не мешает.
local questPop: Frame? = nil
local news: { { string } } = {} -- ждут своей очереди
local popNews: (first: string, second: string) -> ()
popNews = function(first, second)
	if questPop then
		if #news < 4 then
			table.insert(news, { first, second })
		end
		return
	end
	local box = frame(if UiPets.open then page else hud, 0, 0, 380, 64, INK, 16)
	box.Name, box.AnchorPoint, box.ZIndex = "QuestDone", V2(0.5, 0.5), 60
	edge(box, MINT, 3)
	local size = hud.AbsoluteSize
	local grow = math.clamp(size.X / 900, 0.7, 1.2)
	new("UIScale", box, { Scale = grow })
	text(box, 10, 6, 360, 26, first, 17, CREAM, Enum.Font.GothamBlack).TextTruncate = Enum.TextTruncate.AtEnd
	text(box, 10, 32, 360, 26, second, 17, GOLD, Enum.Font.GothamBlack)
	questPop = box
	box.Position = UDim2.fromScale(0.5, -0.1)
	TweenService:Create(box, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, 0, 0, 70 + 32 * grow) }):Play() -- ниже слов персонажа в сцене
	PetSounds.play("coins", 0.6)
	task.delay(2.6, function()
		questPop = nil
		box:Destroy()
		local following = table.remove(news, 1)
		if following then
			popNews(following[1], following[2])
		end
	end)
end

PetData.changed:Connect(function(extra)
	local view = PetData.view
	if view then
		freeSince, freeLeft = os.clock(), view.nextFree
	end
	refreshBadges()
	if view and view.quests then
		todoCount.Text = `{Quests.complete(view.quests)}/3`
	end
	refresh()
	if extra.quest then
		local quest = extra.quest
		popNews("✅ " .. table.concat(quest.texts, ", "), `+{quest.coins} монет` .. (if quest.spins > 0 then `  и  +{quest.spins} спин 🎁` else ""))
	end
	if extra.big then
		if extra.big.party then
			popNews("Общая посылка доставлена!", if extra.big.coins > 0 then `+{extra.big.coins} монет каждому` else "Спасибо всем курьерам!")
		else
			popNews("Общая посылка сервера", `Довезли вместе: {extra.big.count}/{extra.big.goal}`)
		end
	end
	if extra.like then
		popNews(`❤ {extra.like}`, "Классный гараж!")
	end
	if extra.card then
		popNews(`Открытка {extra.card.count}/3!`, `+{extra.card.coins} монет` .. (if extra.card.spins > 0 then `  и  +{extra.card.spins} спин 🎁` else ""))
	end
	if extra.steps and #extra.steps > 0 then
		popNews(`Ступень {Season.level(view.season.xp)}!`, "Награда сезона уже у тебя")
	end
	for _, set in Collections.sets do
		if extra.sets and table.find(extra.sets, set.id) then
			-- Сначала пусть питомец появится, потом поздравление.
			task.spawn(function()
				while busy do
					task.wait(0.2)
				end
				popNews(`{set.badge} Коллекция собрана!`, `След «{set.name}» и знак у имени`)
			end)
		end
	end
	if extra.coins then -- 0: дневной предел, чек об этом скажет
		if not UiReceipt.print(extra.coins, if view then view.coins else extra.coins) and extra.coins > 0 then -- после доставки монеты показывает чек
			popCoins(extra.coins)
		end
	end
	if extra.bought then
		local item = Shop.byKey[extra.bought]
		-- Особого питомца показываем с его собственным появлением.
		if item.pets and UiPets.open and not busy then
			busy, lastPay = true, "none"
			header.Visible = false
			for _, panel in panels do
				panel.Visible = false
			end
			local id = item.pets[1]
			present(id, true, view.pets[id] or 1)
		else
			PetSounds.play("coins")
			toast(`Спасибо! {item.name}`)
		end
	elseif extra.gift and extra.gift > 0 and UiPets.open then
		toast(`Подарок дня: +{extra.gift} бесплатных спина`)
	end
end)

local hiddenGuis: { ScreenGui } = {}
function UiPets.show(name: string?)
	if UiPets.open then
		return
	end
	UiPets.open, busy, tab = true, false, name or "chests"
	-- Остальные надписи на это время прячем.
	for _, other in playerGui:GetChildren() do
		if other:IsA("ScreenGui") and other.Enabled and other ~= gui and other ~= flashGui then
			table.insert(hiddenGuis, other)
			other.Enabled = false
		end
	end
	gui.Enabled, flashGui.Enabled = true, true
	closing += 1 -- прошлое закрытие больше не считается
	header.Visible, result.Visible, strip.Visible, skipHint.Visible = true, false, false, false
	fit()
	-- Окно выезжает плавно. Сдвигаем, а не увеличиваем: размер уже подогнан под экран.
	page.Position = UDim2.fromScale(0.5, 0.58)
	TweenService:Create(page, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	PetData.loadPrices()
	PetRoom.open()
	PetRoom.chest(currentChest().id)
	Sounds.menu(true)
	refresh()
end

function UiPets.hide()
	if not UiPets.open or busy then
		return
	end
	UiPets.open = false
	UiGarage.hide()
	PetRoom.close()
	clearPool()
	flashGui.Enabled = false
	-- Окно быстро уезжает вниз, игра уже видна.
	closing += 1
	local mine = closing
	TweenService:Create(page, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromScale(0.5, 1.5) }):Play()
	task.delay(0.16, function()
		if mine == closing then
			gui.Enabled = false
		end
	end)
	for _, other in hiddenGuis do
		if other.Parent then
			other.Enabled = true
		end
	end
	table.clear(hiddenGuis)
	Sounds.menu(false)
end

-- Каждый кадр из Main: показывать ли кнопку с лапкой.
function UiPets.update(visible: boolean)
	paw.Visible, todo.Visible = visible, visible and PetData.view ~= nil
end
paw.Activated:Connect(function()
	UiPets.show()
end)
todo.Activated:Connect(function()
	UiPets.show("quests")
end)

UserInputService.InputBegan:Connect(function(input, processed)
	-- Геймпад: B закрывает верхнее окно.
	if UiPets.open and not busy and input.KeyCode == Enum.KeyCode.ButtonB then
		if showcase.Visible then
			showcase.Visible, shownItem = false, nil
		elseif UiGarage.open then
			UiGarage.hide()
		else
			UiPets.hide()
		end
		return
	end
	if not UiPets.open or not busy or result.Visible then
		return
	end
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 or (kind == Enum.UserInputType.Keyboard and not processed) or Pad.is(input) and Pad.isSkip(input) then
		if strip.Visible then
			skipped = true
		else
			PetRoom.skip()
		end
	end
end)

local lastSecond = 0
RunService.RenderStepped:Connect(function(dt)
	if not UiPets.open then
		return
	end
	if not busy then
		buildSome()
	end
	PetRoom.update(math.min(dt, 0.1))
	flash.BackgroundTransparency = 1 - PetRoom.flash * 0.85
	if tab == "pets" and sideView and not busy then
		PetModel.pose(sideView.body, CFrame.Angles(0, os.clock() * 0.7, 0), os.clock(), 1)
	end
	if tab ~= "shop" then
		showcase.Visible, shownItem = false, nil
	elseif showcase.Visible then
		drawExhibit(dt)
	end
	if tab ~= "skins" or busy then
		UiGarage.hide()
	end
	UiGarage.update(os.clock())
	if tab == "skins" and skinCar and not busy and not UiGarage.open then
		SkinModel.pose(skinCar, CFrame.Angles(0, os.clock() * 0.7, 0), os.clock(), 0.4)
	end
	if tab == "chests" and not busy and os.clock() - lastSecond > 1 then
		lastSecond = os.clock()
		refreshButtons()
	end
end)

gui.Parent, flashGui.Parent, hud.Parent = playerGui, playerGui, playerGui
return UiPets
