-- Лист знакомых в меню «Уровни»: все персонажи карты. Кому уже привёз посылку, тот виден, остальные пока тени.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Friends = require(Shared:WaitForChild("Friends"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local Cutscene = require(script.Parent:WaitForChild("Cutscene"))

local rgb = Color3.fromRGB
local INK, CREAM, MINT, SLATE, SHADE = rgb(23, 30, 50), rgb(255, 241, 202), rgb(79, 238, 187), rgb(56, 74, 105), rgb(34, 40, 66)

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
	local columns = if size.X > size.Y then 4 else 2
	local width = math.max(columns * 238 + 12, 560)
	local left = (width - columns * 238) / 2 + 4
	local rows = 8 // columns
	page.Size = UDim2.fromOffset(width, 74 + rows * 238)
	local heading = label(page, 150, 4, width - 300, 32, 26, CREAM)
	local count = label(page, 150, 34, width - 300, 24, 17, MINT)

	local link: RBXScriptConnection? = nil
	local index = 1
	local function draw()
		cards:ClearAllChildren()
		local id = Level.ids[index]
		local met = UiFriends.met()
		heading.Text = Level.nameOf(id)
		count.Text = `Знакомые: {Friends.count(met)}/{Friends.total}`
		for i, route in Level.routesOf(id) do
			local times = met[route.id]
			local card = Instance.new("Frame")
			card.Name = "Friend" .. i
			card.Position = UDim2.fromOffset(left + (i - 1) % columns * 238, (i - 1) // columns * 238)
			card.Size, card.BackgroundColor3, card.BorderSizePixel = UDim2.fromOffset(230, 230), if times then rgb(64, 104, 168) else INK, 0
			corner(card, 18)
			local view = Instance.new("ViewportFrame")
			view.BackgroundTransparency, view.Size = 1, UDim2.new(1, 0, 1, -56)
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
			label(card, 8, 172, 214, 28, 18, if times then CREAM else rgb(120, 134, 165)).Text = if times then route.name else "???"
			label(card, 8, 199, 214, 22, 15, MINT).Text = if times then `Посылок: {times}` else "Ждёт посылку"
			card.Parent = cards
		end
	end
	local function turn(by: number)
		index = (index - 1 + by) % #Level.ids + 1
		draw()
	end
	button(page, "Back", 0, 140, "Назад", function()
		if link then
			link:Disconnect()
		end
		page:Destroy()
		onBack()
	end)
	button(page, "Previous", width - 140, 66, "<", function() turn(-1) end)
	button(page, "Next", width - 68, 66, ">", function() turn(1) end)
	local function fit()
		local now = (gui :: any).AbsoluteSize
		scale.Scale = math.min(now.X / (width + 24), now.Y / (74 + rows * 238 + 24), 1.6)
	end
	link = (gui :: any):GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	draw()
	page.Parent = gui
end

return UiFriends
