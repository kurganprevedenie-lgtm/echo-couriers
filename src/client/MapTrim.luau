-- Слабый телефон: у карты прячем самые мелкие детали и оставляем тени только у больших. Стало быстро: всё возвращаем.
-- Когда телефон слабый, решает Pace.luau, зовёт MapLife.client.luau. Какие детали лишние, тоже решает Pace (тест tests/pace.luau).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Pace = require(Shared:WaitForChild("Pace"))

local MapTrim = {}
local MAPS = { Abyss = true, Garden = true, Kitchen = true, Attic = true, Mine = true, Aul = true, IcePort = true, Volcano = true, Airport = true, Lunapark = true, Moscow = true, City = true }
local BATCH = 600 -- столько деталей за кадр, чтобы игра не дёргалась

type Gone = { part: BasePart, parent: Instance }
local gone: { Gone } = {} -- спрятанные мелочи
local dark: { BasePart } = {} -- у кого выключили тень
local run = 0

local function folders(world: Instance): { Instance }
	local list = {}
	for _, child in workspace:GetChildren() do
		if MAPS[child.Name] then
			table.insert(list, child)
		end
	end
	for _, child in world:GetChildren() do -- «Деревня» строится внутри мира
		if child.Name:find("^Village") then
			table.insert(list, child)
		end
	end
	return list
end

function MapTrim.trim(world: Instance)
	run += 1
	local mine, count = run, 0
	for _, folder in folders(world) do
		for _, d in folder:GetDescendants() do
			if not d:IsA("BasePart") then
				continue
			end
			local size = math.max(d.Size.X, d.Size.Y, d.Size.Z)
			if #d:GetChildren() <= 1 and not d:FindFirstChildWhichIsA("ParticleEmitter", true) and Pace.tiny(size, d.Material == Enum.Material.Neon) then
				table.insert(gone, { part = d, parent = d.Parent :: Instance })
				d.Parent = nil
			elseif d.CastShadow and size < Pace.SHADE then
				table.insert(dark, d)
				d.CastShadow = false
			end
			count += 1
			if count % BATCH == 0 then
				task.wait()
				if mine ~= run then
					return -- пока прятали, решение или карта сменились
				end
			end
		end
	end
end

function MapTrim.restore()
	run += 1
	for _, g in gone do
		if g.parent:IsDescendantOf(game) or g.parent.Parent == nil then
			pcall(function() -- папку могли уже убрать насовсем
				g.part.Parent = g.parent
			end)
		end
	end
	for _, p in dark do
		p.CastShadow = true
	end
	table.clear(gone)
	table.clear(dark)
end

return MapTrim
