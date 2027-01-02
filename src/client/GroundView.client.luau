-- Износ земли (klarik9107): грязь у стен, пятна, потёртости и трещины одной картинкой на всю карту. Поэтому узор нигде не повторяется.
-- Что где рисовать, решает src/shared/Ground.luau. Картинка считается один раз по частям (EditableImage).
-- В опубликованной игре владелец включает «Allow Mesh / Image APIs». Не включил: земля просто чистая.
local AssetService = game:GetService("AssetService") :: any
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInput = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Ground = require(Shared:WaitForChild("Ground"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local FLOOR = 0.235 -- чуть ниже луж и кругов, чуть выше дороги
local BUSY = 0.004 -- секунд на расчёт за кадр
local phone = UserInput.TouchEnabled and not UserInput.MouseEnabled

local folder = Instance.new("Folder")
folder.Name = "GroundView"
local id, ticket, images = "", 0, true
local image: any = nil

local function build()
	ticket += 1
	local mine = ticket
	folder:ClearAllChildren()
	if image then
		image:Destroy()
		image = nil
	end
	local tier = Config.tier(phone, false)
	if not images or tier.ground == 0 or not Ground.maps[id] then
		return
	end
	task.wait(1)
	local since = os.clock()
	local stop = false
	local function rest()
		if os.clock() - since > BUSY then
			task.wait()
			since = os.clock()
			stop = mine ~= ticket
			if stop then
				error("stop", 0)
			end
		end
	end
	local field, pixels
	local fine, why = pcall(function()
		field = Ground.field(rest)
		pixels = Ground.paint(field, tier.ground, Config.Wear * tier.wear, rest)
	end)
	if stop then
		return -- карта сменилась, эта картинка уже не нужна
	end
	assert(fine, why)
	local ok, bad = pcall(function()
		local size = Vector2.new(tier.ground, tier.ground)
		local new = assert(AssetService:CreateEditableImage({ Size = size }), "no image memory")
		new:WritePixelsBuffer(Vector2.zero, size, pixels)
		image = new
		local sheet = Instance.new("Part")
		sheet.Name, sheet.Size, sheet.CFrame = "Wear", Vector3.new(field.half * 2, 0.05, field.half * 2), CFrame.new(0, FLOOR - 0.025, 0)
		sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch, sheet.CastShadow, sheet.Transparency = true, false, false, false, false, 1
		local decal = Instance.new("Decal") :: any
		decal.Face, decal.Transparency = Enum.NormalId.Top, 1
		decal.TextureContent = (Content :: any).fromObject(new)
		decal.Parent = sheet
		sheet.Parent = folder
		TweenService:Create(decal, TweenInfo.new(1.5), { Transparency = 0 }):Play() -- проступает, а не выскакивает
	end)
	if not ok then
		images = false
		warn(`GroundView: no images: {bad}`)
	end
end

local wait = 0
RunService.RenderStepped:Connect(function(dt)
	wait -= dt
	if wait > 0 then
		return
	end
	wait = 0.25
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		id = Level.id
		task.spawn(build)
	end
end)
