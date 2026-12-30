-- Гараж курьера: своя комната с машинами, питомцами и кубками. Можно заглянуть к другим игрокам сервера и поставить сердечко.
-- Что где стоит, решает Garage.luau. Открывается из вкладки «Машины» окна питомцев.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Garage = require(Shared:WaitForChild("Garage"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local SkinModel = require(Shared:WaitForChild("SkinModel"))
local Pad = require(script.Parent:WaitForChild("Pad"))
local PetData = require(script.Parent:WaitForChild("PetData"))
local Sounds = require(script.Parent:WaitForChild("Sounds"))

local rgb, V = Color3.fromRGB, Vector3.new
local INK, NIGHT, SLATE, CREAM, MINT, GOLD, PINK = rgb(23, 30, 50), rgb(32, 40, 70), rgb(56, 74, 105), rgb(255, 241, 202), rgb(79, 238, 187), rgb(255, 206, 78), rgb(255, 105, 125)
local CUPS = { rgb(205, 127, 70), rgb(205, 214, 230), rgb(255, 206, 78) } -- бронза, серебро, золото
local FOV, ASPECT = 30, 928 / 372

local me = Players.LocalPlayer
local UiGarage = { open = false }

local panel: Frame
local box: Frame
local title: TextLabel
local facts: TextLabel
local heart: TextButton
local back: TextButton
local arrows: { TextButton } = {}

local owner: Player = me
local ticket = 0 -- номер визита: поздний ответ сервера для прошлого гаража не нужен
local liked: { [Player]: boolean } = {}
local pending: { () -> () } = {} -- модели ставим по одной за кадр, чтобы телефон не дёргался
local car: SkinModel.Car? = nil
local pets: { PetModel.Body } = {}
local gladUntil = 0

local function part(parent: Instance, size: Vector3, at: Vector3, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Anchored, p.Size, p.Position, p.Color = true, size, at, color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

local function clear()
	table.clear(pending)
	table.clear(pets)
	car = nil
	for _, old in box:GetChildren() do
		if old:IsA("ViewportFrame") then
			old:Destroy()
		end
	end
end

local function build(card: Garage.Card)
	clear()
	local view = Instance.new("ViewportFrame")
	view.Size, view.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	view.Ambient, view.LightColor, view.LightDirection = rgb(180, 182, 205), rgb(255, 248, 232), V(-0.4, -1, 0.8)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 14)
	corner.Parent = view

	local room = Garage.layout(card)
	local w, wall = room.width + 40, Garage.WALL
	part(view, V(w, 1, 60), V(0, -0.5, 0), rgb(62, 78, 128))
	part(view, V(w, 30, 1), V(0, 15, wall + 0.5), rgb(88, 106, 168))
	local shelf = if #card.cars > 4 then 11 else 7.5 -- в маленькой комнате камера ближе, полка ниже
	part(view, V(w, 0.5, 0.4), V(0, shelf - 2, wall - 0.3), rgb(110, 215, 255), Enum.Material.Neon)
	part(view, V(w, 0.6, 1.6), V(0, shelf, wall - 0.8), rgb(214, 160, 96)) -- полка с кубками
	if #card.cars > 4 then
		part(view, V(room.width, Garage.ROWS[2].y, 7.4), V(0, Garage.ROWS[2].y / 2, Garage.ROWS[2].z), rgb(74, 92, 148))
	end
	for i, stars in card.cups do
		local x = -(i - (#card.cups + 1) / 2) * room.width * 0.92 / #card.cups -- камера смотрит вдоль +Z, поэтому слева направо это от плюса к минусу
		if stars > 0 then
			local color = CUPS[stars]
			part(view, V(1.1, 0.4, 1.1), V(x, shelf + 0.5, wall - 0.8), INK)
			part(view, V(0.35, 0.8, 0.35), V(x, shelf + 1.1, wall - 0.8), color)
			part(view, V(1.5, 1.2, 1.2), V(x, shelf + 2, wall - 0.8), color)
			part(view, V(2.3, 0.3, 0.4), V(x, shelf + 2.1, wall - 0.8), color)
		else
			part(view, V(1.1, 0.2, 1.1), V(x, shelf + 0.4, wall - 0.8), SLATE) -- место ждёт
		end
	end
	local plate = part(view, V(0.7, 9.4, 9.4), V(0, 0.2, -4), CREAM)
	plate.Shape = Enum.PartType.Cylinder
	plate.CFrame = CFrame.new(0, 0.2, -4) * CFrame.Angles(0, 0, math.pi / 2)

	table.insert(pending, function()
		local main = SkinModel.new(if SkinModel.has(card.car) then card.car else "cart")
		main.body.model.Parent = view
		car = main
	end)
	for _, id in card.pets do
		if PetModel.has(id) then
			table.insert(pending, function()
				local pet = PetModel.new(id, 1.05)
				pet.model.Parent = view
				table.insert(pets, pet)
			end)
		end
	end
	for i, id in card.cars do
		local at = room.cars[i]
		if at and SkinModel.has(id) then
			table.insert(pending, function()
				local parked = SkinModel.new(id)
				SkinModel.pose(parked, CFrame.new(at.x, at.y, at.z) * CFrame.Angles(0, -0.35, 0), i, 0)
				parked.body.model.Parent = view
			end)
		end
	end

	local camera = Instance.new("Camera")
	camera.FieldOfView = FOV
	local far = room.width / 2 / (math.tan(math.rad(FOV / 2)) * ASPECT)
	camera.CFrame = CFrame.lookAt(V(0, 5 + far * 0.24, -6 - far), V(0, 2.2 + far * 0.05, 4))
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = box

	facts.Text = `★ {card.stars} · 📦 {card.trips}` .. (if card.badges ~= "" then ` · {card.badges}` else "")
end

local function neighbours(): { Player }
	local list = { me }
	for _, player in Players:GetPlayers() do
		if player ~= me then
			table.insert(list, player)
		end
	end
	return list
end

local function drawButtons()
	local many = #neighbours() > 1
	for _, arrow in arrows do
		arrow.Visible = many
	end
	heart.Visible = owner ~= me
	heart.Text = if liked[owner] then "❤" else "🤍"
end

local function visit(player: Player)
	owner = player
	ticket += 1
	local mine = ticket
	title.Text = if player == me then "Мой гараж" else `Гараж: {player.DisplayName}`
	drawButtons()
	if player == me then
		if PetData.view then
			build(Garage.card(PetData.view))
		end
		return
	end
	clear()
	facts.Text = "Загрузка…"
	task.spawn(function()
		local card = PetData.ask("garage", player.UserId)
		if mine ~= ticket or not UiGarage.open then
			return
		elseif type(card) == "table" and card.cars then
			build(card)
		else
			facts.Text = "Гараж закрыт"
		end
	end)
end

-- Соседний гараж: 1 следующий, -1 прошлый.
function UiGarage.visit(by: number)
	local list = neighbours()
	local at = table.find(list, owner) or 1
	Sounds.menu(true)
	visit(list[(at - 1 + by) % #list + 1])
end

-- Сердечко хозяину гаража, один раз.
function UiGarage.like()
	if owner ~= me and not liked[owner] then
		liked[owner] = true
		drawButtons()
		gladUntil = os.clock() + 2
		Sounds.pickup()
		task.spawn(PetData.ask, "like", owner.UserId)
	end
end

-- kit: помощники окна питомцев (frame, text, button), чтобы всё выглядело одинаково.
function UiGarage.build(page: Instance, kit: any)
	panel = kit.frame(page, 16, 66, 928, 462, INK, 18)
	panel.Name, panel.Visible, panel.ZIndex = "Garage", false, 30
	box = kit.frame(panel, 0, 64, 928, 372, NIGHT, 14)
	panel.Active, box.Active = true, true -- нажатия не проходят к машинам под окном
	title = kit.text(panel, 250, 8, 428, 30, "", 23, CREAM, Enum.Font.GothamBlack)
	title.TextTruncate = Enum.TextTruncate.AtEnd
	facts = kit.text(panel, 250, 38, 428, 22, "", 16, GOLD, Enum.Font.GothamBlack)
	arrows[1] = kit.button(panel, 176, 8, 64, 50, "‹", 34, MINT, function()
		UiGarage.visit(-1)
	end)
	arrows[2] = kit.button(panel, 688, 8, 64, 50, "›", 34, MINT, function()
		UiGarage.visit(1)
	end)
	back = kit.button(panel, 12, 8, 120, 50, "Назад", 18, CREAM, UiGarage.hide)
	heart = kit.button(panel, 846, 8, 70, 50, "🤍", 26, PINK, function()
		UiGarage.like()
	end)
	-- Коснулся комнаты: питомцы прыгают от радости.
	box.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			gladUntil = os.clock() + 1.4
			Sounds.hop(true)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		liked[player] = nil
		if UiGarage.open then
			task.defer(function() -- игрок уже исчез из списка
				if owner == player then
					visit(me)
				else
					drawButtons()
				end
			end)
		end
	end)
end

function UiGarage.show()
	if not PetData.view then
		return
	end
	UiGarage.open, panel.Visible = true, true
	Pad.focus(back)
	visit(me)
end

function UiGarage.hide()
	if UiGarage.open then
		UiGarage.open, panel.Visible = false, false
		ticket += 1
		clear()
	end
end

-- Каждый кадр, пока окно открыто.
function UiGarage.update(now: number)
	if not UiGarage.open then
		return
	end
	local job = table.remove(pending, 1)
	if job then
		job()
	end
	if car then
		SkinModel.pose(car, CFrame.new(0, 0.55, -4) * CFrame.Angles(0, now * 0.5, 0), now, 0.4)
	end
	local glad = now < gladUntil
	for i, pet in pets do
		local x, z, yaw = Garage.walk(i, now)
		local up = if glad then math.abs(math.sin(now * 9 + i)) * 1.6 else 0
		PetModel.pose(pet, CFrame.new(x, up, z) * CFrame.Angles(0, yaw, 0), now + i, if glad then 1.6 else 0.7)
	end
end

return UiGarage
