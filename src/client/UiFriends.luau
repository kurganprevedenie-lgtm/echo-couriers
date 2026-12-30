-- Лист знакомых в меню «Уровни»: все персонажи карты. Кому уже привёз посылку, тот виден, остальные пока тени.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Friends = require(Shared:WaitForChild("Friends"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))
local CargoModel = require(Shared:WaitForChild("CargoModel"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Postcards = require(Shared:WaitForChild("Postcards"))

local rgb = Color3.fromRGB
local INK, CREAM, MINT, SLATE, SHADE, GOLD = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187), rgb(56, 74, 105), rgb(34, 40, 66), rgb(255, 206, 78)

local UiFriends = {}

function UiFriends.met(): { [string]: number }
	return PetData.view and PetData.view.friends or {}
end

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end
local function label(parent: Instance, x: number, y: number, w: number, h: number, size: number, color: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	l.Font, l.TextSize, l.TextColor3, l.TextTruncate = Enum.Font.GothamBlack, size, color, Enum.TextTruncate.AtEnd
	l.Parent = parent
	return l
end
local function button(parent: Instance, name: string, x: number, w: number, text: string, act: () -> ())
	local b = Instance.new("TextButton")
	b.Name, b.Position, b.Size = name, UDim2.fromOffset(x, 0), UDim2.fromOffset(w, 60)
	b.BackgroundColor3, b.TextColor3, b.Font, b.TextSize, b.Text = SLATE, CREAM, Enum.Font.GothamBlack, 22, text
	corner(b, 14)
	b.Parent = parent
	b.Activated:Connect(act)
end

-- Открывает лист поверх меню. onBack: игрок вернулся к уровням.
function UiFriends.show(gui: Instance, onBack: () -> ())
	local page = Instance.new("Frame")
	page.Name, page.BackgroundTransparency = "FriendsPage", 1
	page.AnchorPoint, page.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local scale = Instance.new("UIScale")
	scale.Parent = page
	local cards = Instance.new("Frame")
	cards.Name, cards.BackgroundTransparency = "Cards", 1
	cards.Position, cards.Size = UDim2.fromOffset(0, 74), UDim2.new(1, 0, 1, -74)
	cards.Parent = page

	local size = (gui :: any).AbsoluteSize
	local wide = size.X > size.Y
	local columns, width, left, rows = 4, 0, 0, 2 -- у больших карт знакомых больше восьми: считаем для каждой карты
	local heading = label(page, 150, 4, 260, 32, 26, CREAM)
	local count = label(page, 150, 34, 260, 24, 17, MINT)

	local link: RBXScriptConnection? = nil
	-- Персонажей собираем по одному за кадр, чтобы листание не дёргалось.
	local waiting: { () -> () } = {}
	local builder: RBXScriptConnection? = nil
	local function stop()
		table.clear(waiting)
		if builder then
			builder:Disconnect()
			builder = nil
		end
	end
	local function work()
		local job = table.remove(waiting, 1)
		if job then
			job()
		else
			stop()
		end
	end
	local index = 1
	local function fit()
		local now = (gui :: any).AbsoluteSize
		scale.Scale = math.min(now.X / (width + 24), now.Y / (74 + rows * 238 + 114), 1.6)
	end
	local function draw()
		stop()
		cards:ClearAllChildren()
		local id = Level.ids[index]
		local many = #Level.peopleOf(id)
		columns = if wide then (if many > 10 then 6 elseif many > 8 then 5 else 4) else (if many > 8 then 3 else 2)
		rows = math.ceil(many / columns)
		width = math.max(columns * 238 + 12, 560)
		left = (width - columns * 238) / 2 + 4
		page.Size = UDim2.fromOffset(width, 74 + rows * 238 + 90)
		heading.Size, count.Size = UDim2.fromOffset(width - 300, 32), UDim2.fromOffset(width - 300, 24)
		for name, x in { Previous = width - 140, Next = width - 68 } do
			local b = page:FindFirstChild(name) :: any
			if b then
				b.Position = UDim2.fromOffset(x, 0)
			end
		end
		fit()
		local met = UiFriends.met()
		heading.Text = Level.nameOf(id)
		count.Text = `Знакомые: {Friends.count(met)}/{Friends.total}`
		-- Найденные открытки с историей, остальные ещё спрятаны.
		local found = PetData.view and PetData.view.cards
		for i, words in Postcards.story[id] or {} do
			local has = Postcards.has(found, id, i)
			local w = (width - 24) / 3
			local paper = Instance.new("Frame")
			paper.Name, paper.BorderSizePixel = "Postcard" .. i, 0
			paper.Position, paper.Size = UDim2.fromOffset(8 + (i - 1) * (w + 4), rows * 238 + 4), UDim2.fromOffset(w, 80)
			paper.BackgroundColor3 = if has then CREAM else INK
			corner(paper, 12)
			local text = label(paper, 8, 4, w - 16, 72, 17, if has then INK else rgb(120, 134, 165))
			text.TextWrapped, text.Font, text.TextScaled = true, Enum.Font.GothamBold, true
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = 17
			limit.Parent = text
			text.Text = if has then words else "Открытка спрятана на карте"
			paper.Parent = cards
		end
		for i, route in Level.peopleOf(id) do
			local times = met[route.id]
			local card = Instance.new("Frame")
			card.Name = "Friend" .. i
			card.Position = UDim2.fromOffset(left + (i - 1) % columns * 238, (i - 1) // columns * 238)
			card.Size, card.BackgroundColor3, card.BorderSizePixel = UDim2.fromOffset(230, 230), if times then rgb(64, 104, 168) else INK, 0
			corner(card, 18)
			table.insert(waiting, function()
				local view = Instance.new("ViewportFrame")
				view.BackgroundTransparency, view.Size, view.ZIndex = 1, UDim2.new(1, 0, 1, -56), 0 -- сердечки и имя сверху
				view.Ambient, view.LightColor, view.LightDirection = rgb(195, 195, 210), rgb(255, 250, 240), Vector3.new(0.4, -1, 1)
				local actor = Cutscene.actor(route.id, i, 5, 5.6)
				if not times then -- незнакомец: только тень
					for _, p in actor:GetDescendants() do
						if p:IsA("SurfaceAppearance") then
							p:Destroy()
						elseif p:IsA("BasePart") then
							p.Color, p.Material = SHADE, Enum.Material.SmoothPlastic
							if p:IsA("MeshPart") then
								p.TextureID = ""
							end
						end
					end
					view.Ambient, view.LightColor = Color3.new(1, 1, 1), Color3.new()
				end
				actor.Parent = view
				local camera = Instance.new("Camera")
				camera.FieldOfView = 34
				camera.CFrame = CFrame.lookAt(Vector3.new(-2.5, 4, -10.5), Vector3.new(0, 2.4, 0))
				camera.Parent = view
				view.CurrentCamera = camera
				view.Parent = card
			end)
			-- Дружба: сердечки, у лучшего друга золотая рамка и наклейка с тем, что ему возили.
			local level = Friends.level(times)
			if times then
				for i, look in { { #Friends.STEPS, rgb(44, 72, 122) }, { level, rgb(255, 130, 160) } } do -- тёмные сердечки, поверх розовые
					local hearts = label(card, 10, 6, 130, 26, 22, look[2] :: Color3)
					hearts.Name, hearts.Text, hearts.TextXAlignment, hearts.ZIndex = "Hearts" .. i, string.rep("♥", look[1] :: number), Enum.TextXAlignment.Left, i + 1
				end
			end
			if level == #Friends.STEPS then
				local rim = Instance.new("UIStroke")
				rim.Color, rim.Thickness = GOLD, 5
				rim.Parent = card
				local sticker = Instance.new("ViewportFrame")
				sticker.Name, sticker.ZIndex = "Sticker", 3
				sticker.Size, sticker.Position, sticker.Rotation = UDim2.fromOffset(66, 66), UDim2.fromOffset(156, 6), 10
				sticker.BackgroundColor3, sticker.BorderSizePixel = CREAM, 0
				sticker.Ambient, sticker.LightColor = rgb(205, 205, 215), rgb(255, 250, 240)
				corner(sticker, 33)
				local gift = CargoModel.new(route.id, 1)
				PetModel.place(gift, CFrame.Angles(0, 0.35, 0), {})
				gift.model.Parent = sticker
				local eye = Instance.new("Camera")
				eye.FieldOfView, eye.CFrame = 34, CFrame.lookAt(Vector3.new(0, 1, -5.4), Vector3.new(0, 0.05, 0))
				eye.Parent = sticker
				sticker.CurrentCamera = eye
				sticker.Parent = card
			end
			label(card, 8, 172, 214, 28, 18, if times then CREAM else rgb(120, 134, 165)).Text = if times then route.name else "???"
			label(card, 8, 199, 214, 22, 15, MINT).Text = if times then `Посылок: {times}` else "Ждёт посылку"
			card.Parent = cards
		end
		builder = RunService.RenderStepped:Connect(work)
	end
	local function turn(by: number)
		index = (index - 1 + by) % #Level.ids + 1
		draw()
	end
	button(page, "Back", 0, 140, "Назад", function()
		if link then
			link:Disconnect()
		end
		stop()
		page:Destroy()
		onBack()
	end)
	button(page, "Previous", 420, 66, "<", function() turn(-1) end)
	button(page, "Next", 492, 66, ">", function() turn(1) end)
	link = (gui :: any):GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	draw()
	page.Parent = gui
end

return UiFriends
