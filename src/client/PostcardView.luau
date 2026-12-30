-- Спрятанные открытки на карте и листок с историей. Где лежат и что написано: src/shared/Postcards.luau.
-- Нашёл: открытка улетает, сервер даёт монеты. Историю показываем перед следующим стартом, пока время не идёт.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Postcards = require(Shared:WaitForChild("Postcards"))
local PetData = require(script.Parent:WaitForChild("PetData"))

local rgb = Color3.fromRGB
local INK, CREAM, RED = rgb(23, 30, 50), rgb(255, 246, 222), rgb(226, 92, 84)

local PostcardView = {}

type Card = { index: number, x: number, z: number, body: PetModel.Body, flew: number? }
local shown: { Card } = {}
local mapShown = ""
local mine: { [string]: boolean } = {} -- нашёл только что, а сервер ещё не ответил
local clock = 0

local function build(k)
	k.box(0, 0, 0, 2.6, 1.8, 0.14, CREAM)
	k.box(0, 0, -0.09, 2.3, 1.5, 0.04, rgb(150, 214, 240))
	k.egg(-0.45, -0.3, -0.13, 1.4, 0.8, 0.05, rgb(120, 196, 120))
	k.egg(0.5, -0.4, -0.14, 1.2, 0.6, 0.05, rgb(96, 172, 104))
	k.egg(0.5, 0.35, -0.13, 0.5, 0.5, 0.05, rgb(255, 220, 110), nil, Enum.Material.Neon)
	k.box(-0.85, 0.5, -0.13, 0.5, 0.42, 0.05, RED)
	for i = -1, 1 do k.box(0.1, i * 0.35, 0.1, 1.9, 0.08, 0.04, rgb(170, 150, 130)) end
end

-- Новая поездка: показываем на карте ещё не найденные.
function PostcardView.show(world: Instance, hidden: boolean?)
	local cards = PetData.view and PetData.view.cards
	if mapShown == Level.id and #shown > 0 and not hidden then
		return
	end
	for _, card in shown do
		card.body.model:Destroy()
	end
	table.clear(shown)
	mapShown = Level.id
	if hidden or not cards then
		return -- в гонке не отвлекаем, без сохранения не показываем
	end
	for i, spot in Postcards.places[Level.id] or {} do
		if not Postcards.has(cards, Level.id, i) and not mine[Level.id .. i] then
			local body = PetModel.make("Postcard", build, 1.5)
			for _, piece in body.pieces do
				piece.part.CastShadow = false
			end
			body.model.Parent = world
			table.insert(shown, { index = i, x = spot[1], z = spot[2], body = body })
		end
	end
end

local reading: { map: string, index: number }? = nil

-- Каждый кадр: покачиваем, проверяем, не наехал ли игрок. true: только что нашёл.
function PostcardView.update(dt: number, x: number, z: number, driving: boolean): boolean
	clock += dt
	local found = false
	for i = #shown, 1, -1 do
		local card = shown[i]
		if card.flew then
			card.flew += dt
			local k = math.min(card.flew / 0.8, 1)
			PetModel.place(card.body, CFrame.new(card.x, 1.8 + k * 9, card.z) * CFrame.Angles(0, k * 14, 0), {}, math.max(1 - k, 0.02))
			if k >= 1 then
				card.body.model:Destroy()
				table.remove(shown, i)
			end
		else
			PetModel.place(card.body, CFrame.new(card.x, 1.9 + math.sin(clock * 2 + i) * 0.25, card.z) * CFrame.Angles(-0.5, math.sin(clock * 0.9 + i) * 0.5 + math.pi, 0), {})
			if driving and (card.x - x) ^ 2 + (card.z - z) ^ 2 < Postcards.RADIUS ^ 2 then
				card.flew, found = 0, true
				mine[Level.id .. card.index] = true
				reading = { map = Level.id, index = card.index }
				task.spawn(PetData.ask, "card", Level.id, card.index)
			end
		end
	end
	return found
end

-- Листок с историей
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "PostcardUi", false, 4, false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local paper = Instance.new("Frame")
paper.Name, paper.AnchorPoint, paper.Position = "Paper", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
paper.Size, paper.BackgroundColor3, paper.BorderSizePixel = UDim2.fromOffset(430, 176), CREAM, 0
paper.Rotation = -2
paper.Parent = gui
local scale = Instance.new("UIScale")
scale.Parent = paper
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = paper
local edge = Instance.new("UIStroke")
edge.Color, edge.Thickness = RED, 5
edge.Parent = paper
local function label(y: number, h: number, size: number, color: Color3, font: Enum.Font): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Position, l.Size = 1, UDim2.fromOffset(24, y), UDim2.fromOffset(382, h)
	l.Font, l.TextSize, l.TextColor3, l.TextWrapped = font, size, color, true
	l.Parent = paper
	return l
end
local heading = label(12, 28, 18, RED, Enum.Font.GothamBlack)
local words = label(42, 118, 24, INK, Enum.Font.GothamBold)

function PostcardView.put(map: string, index: number)
	reading = { map = map, index = index }
end

-- visible: игра ждёт газа, можно спокойно прочитать. Поехал: листок убран.
function PostcardView.read(visible: boolean, driving: boolean)
	if not reading then
		return
	end
	if visible and not gui.Enabled then
		heading.Text = `Открытка {reading.index} из 3`
		words.Text = Postcards.story[reading.map][reading.index]
		local size = gui.AbsoluteSize
		local full = math.clamp(math.min(size.X / 640, size.Y / 420), 0.6, 1.4)
		scale.Scale = full * 0.6
		gui.Enabled = true
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = full }):Play()
	elseif gui.Enabled and not visible then
		gui.Enabled = false
		if driving then
			reading = nil
		end
	end
end

return PostcardView
