-- Короткая сцена после доставки: персонаж выходит и говорит одну фразу.
-- Модели лежат в src/shared/Characters. Нет модели или она сломана: выходит временный робот.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Characters = Shared:WaitForChild("Characters")
local Level = require(Shared:WaitForChild("Level"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))

local Cutscene = {}

local STAGE = Vector3.new(0, 0, 600) -- далеко от карты
local HEIGHT, WIDTH = 6, 7 -- под этот размер подгоняем любую модель

local known = {}
for _, route in Level.routes do
	known[route.id] = true
end
for _, file in Characters:GetChildren() do
	if not known[file.Name] then
		warn(`Персонаж {file.Name}: такого имени нет, список в Characters/README.md`)
	end
end

local stage = Instance.new("Folder")
stage.Name = "CutsceneStage"
local function block(size: Vector3, offset: Vector3, look)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Size = size
	p.Position = STAGE + offset
	p.Color = look.Color
	p.Material = look.Material
	p.Parent = stage
end
block(Vector3.new(80, 1, 50), Vector3.new(0, -0.5, 10), Theme.Floor)
block(Vector3.new(80, 14, 2), Vector3.new(0, 7, 16), Theme.Wall)
block(Vector3.new(8, 0.2, 8), Vector3.new(0, 0.1, 0), Theme.Goal)

local gui = Instance.new("ScreenGui")
gui.Name = "CutsceneUi"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.new(0.5, 0, 1, -16)
panel.Size = UDim2.new(0.9, 0, 0, 104)
panel.BackgroundColor3 = Color3.fromRGB(23, 30, 50)
panel.BackgroundTransparency = 0.1
panel.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(560, 104)
limit.Parent = panel
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel
local function text(y: number, height: number, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.new(0, 16, 0, y)
	label.Size = UDim2.new(1, -32, 0, height)
	label.Font = Enum.Font.GothamBold
	label.TextSize = size
	label.TextColor3 = color
	label.TextWrapped = true
	label.Parent = panel
	return label
end
local nameLabel = text(8, 24, 20, Color3.fromRGB(255, 154, 53))
local lineLabel = text(32, 46, 18, Color3.fromRGB(255, 241, 202))
local hint = text(80, 18, 12, Color3.fromRGB(150, 165, 195))
hint.Text = "Дальше: любая кнопка"

local actor: Model? = nil

local function load(id: string): Model?
	local file = Characters:FindFirstChild(id)
	if not file then
		return nil
	end
	local ok, result = pcall(function()
		local made = if file:IsA("ModuleScript") then (require(file) :: any)() else file:Clone()
		local model = made
		if not made:IsA("Model") then
			model = Instance.new("Model")
			made.Parent = model
		end
		assert(model:FindFirstChildWhichIsA("BasePart", true), "в модели нет деталей")
		return model
	end)
	if not ok then
		warn(`Персонаж {id} не загрузился: {result}`)
		return nil
	end
	return result
end

local function placeholder(index: number): Model
	local model = Instance.new("Model")
	local look = { Color = Color3.fromHSV((index * 0.13) % 1, 0.7, 0.95), Material = Enum.Material.SmoothPlastic }
	RobotModel.new(look, Theme.Eye, 0).Parent = model
	return model
end

function Cutscene.show(index: number)
	local route = Level.routes[index]
	local model = load(route.id) or placeholder(index)
	-- Сварка двигает детали только в мире, поэтому ставим их на места сами. Несколько проходов для цепочек.
	for _ = 1, 4 do
		for _, d in model:GetDescendants() do
			if d:IsA("JointInstance") and d.Part0 and d.Part1 then
				d.Part1.CFrame = d.Part0.CFrame * d.C0 * d.C1:Inverse()
			end
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	-- Точка опоры: середина под ногами.
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new()
	local _, size = model:GetBoundingBox()
	model:ScaleTo(model:GetScale() * math.min(HEIGHT / size.Y, WIDTH / math.max(size.X, size.Z)))
	local box, scaled = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(box.Position - Vector3.new(0, scaled.Y / 2, 0))
	model.Parent = stage
	actor = model
	stage.Parent = workspace
	nameLabel.Text = route.name
	lineLabel.Text = route.after
	gui.Enabled = true
	Cutscene.update(0)
end

function Cutscene.update(t: number)
	if not actor then
		return
	end
	-- Выезжает сбоку, поворачивается лицом к камере и слегка подпрыгивает.
	local arrive = math.clamp(t / 0.8, 0, 1)
	local ease = 1 - (1 - arrive) ^ 3
	local bounce = math.abs(math.sin(t * 5)) * 0.35
	local yaw = (1 - ease) * math.pi / 2 + math.sin(t * 2) * 0.15 * ease
	actor:PivotTo(CFrame.new(STAGE + Vector3.new(16 * (1 - ease), 0.2 + bounce, 0)) * CFrame.Angles(0, yaw, 0))
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(STAGE + Vector3.new(4 - t * 0.4, 6, -17 + t * 0.5), STAGE + Vector3.new(0, 2, 0))
end

function Cutscene.hide()
	gui.Enabled = false
	stage.Parent = nil
	if actor then
		actor:Destroy()
		actor = nil
	end
end

return Cutscene
