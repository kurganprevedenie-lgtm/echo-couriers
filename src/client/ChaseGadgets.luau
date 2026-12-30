-- Предметы «Облавы», которые живут на карте сами: приманка, дым, прыжок на пружине и помощник. Файл графики (klarik9107).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local rgb = Color3.fromRGB
local M = Enum.Material
local UP = CFrame.Angles(0, 0, math.pi / 2)
local V = Vector3.new

local ChaseGadgets = {}

export type Trip = { path: { { number } }, at: number, back: boolean }
export type Gadgets = {
	decoy: (number?, number?) -> (), -- где стоит приманка, nil: убрать
	smoke: (Vector3?) -> (),
	helper: (number?, number?, string?) -> (), -- где помощник и что несёт
	pulse: () -> (),
}

function ChaseGadgets.new(world: Instance, parcel: (string) -> Model): Gadgets
	local function part(parent: Instance, shape: string, size: Vector3, place: CFrame, color: Color3, glow: boolean?, alpha: number?): Part
		local p = Instance.new("Part")
		p.Shape = (Enum.PartType :: any)[shape]
		p.Size, p.CFrame, p.Color = size, place, color
		p.Material = if glow then M.Neon else M.SmoothPlastic
		p.Transparency = alpha or 0
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = parent
		return p
	end
	local function model(): Model
		local m = Instance.new("Model")
		m.WorldPivot = CFrame.identity
		return m
	end

	-- Надувной робот: покачивается и мигает лампой.
	local decoy = model()
	part(decoy, "Block", V(3.4, 2, 3.8), CFrame.new(0, 1.8, 0), rgb(255, 110, 25))
	part(decoy, "Ball", V(2.6, 2.6, 2.6), CFrame.new(0, 3.4, -0.4), rgb(255, 150, 80))
	for _, s in { -1, 1 } do
		part(decoy, "Ball", V(0.7, 0.7, 0.7), CFrame.new(s * 0.6, 3.7, -1.5), rgb(23, 30, 50))
		part(decoy, "Cylinder", V(0.7, 1.4, 1.4), CFrame.new(s * 1.8, 0.8, 0), rgb(40, 44, 60))
	end
	local lamp = part(decoy, "Ball", V(1, 1, 1), CFrame.new(0, 5.2, -0.4), rgb(120, 255, 170), true)
	local ring = part(decoy, "Cylinder", V(0.1, 9, 9), CFrame.new(0, 0.2, 0) * UP, rgb(120, 255, 170), true, 0.7)
	local spot: CFrame? = nil

	local puffs = {}
	local cloud = model()
	for n = 0, 8 do
		local a = n * 2.4
		puffs[n + 1] = part(cloud, "Ball", V(5, 5, 5), CFrame.new(math.cos(a) * n * 0.7, 2 + n % 3, math.sin(a) * n * 0.7), rgb(196, 204, 224), false, 0.35)
	end

	-- Помощник: крошечный робот с антенной.
	local helper = model()
	part(helper, "Block", V(1.6, 1, 1.8), CFrame.new(0, 0.9, 0), rgb(110, 230, 190))
	part(helper, "Ball", V(1.3, 1.3, 1.3), CFrame.new(0, 1.9, -0.2), rgb(236, 250, 246))
	for _, s in { -1, 1 } do
		part(helper, "Ball", V(0.36, 0.36, 0.36), CFrame.new(s * 0.3, 2, -0.78), rgb(23, 30, 50))
		part(helper, "Cylinder", V(0.4, 0.8, 0.8), CFrame.new(s * 0.9, 0.4, 0), rgb(40, 44, 60))
	end
	part(helper, "Ball", V(0.4, 0.4, 0.4), CFrame.new(0, 3, -0.2), rgb(255, 206, 78), true)
	local box: Model? = nil
	local boxKind = ""
	local last = Vector3.zero

	return {
		decoy = function(x, z)
			decoy.Parent = if x then world else nil
			spot = if x and z then CFrame.new(x, 0, z) else nil
		end,
		smoke = function(where)
			cloud.Parent = if where then world else nil
			if where then
				cloud:PivotTo(CFrame.new(where) * CFrame.Angles(0, os.clock() * 0.5, 0))
			end
		end,
		helper = function(x, z, kind)
			helper.Parent = if x then world else nil
			if kind ~= boxKind then
				if box then
					box:Destroy()
				end
				box = if kind then parcel(kind) else nil
				boxKind = kind or ""
			end
			if box then
				box.Parent = if x then world else nil
			end
			if x and z then
				local now = V(x, 0, z)
				local place = if (now - last).Magnitude > 0.01 then CFrame.lookAt(now, now + (now - last)) else CFrame.new(now)
				place *= CFrame.new(0, 0.2 * math.abs(math.sin(os.clock() * 9)), 0)
				last = now
				helper:PivotTo(place)
				if box then
					box:PivotTo(place * CFrame.new(0, 3.2, 0))
				end
			end
		end,
		pulse = function()
			if spot then
				local t = os.clock()
				decoy:PivotTo(spot * CFrame.Angles(0.12 * math.sin(t * 3), t * 0.8, 0.12 * math.cos(t * 3)))
				lamp.Transparency = if calm() or math.floor(t * 4) % 2 == 0 then 0 else 0.7
				ring.Transparency = 0.5 + 0.4 * math.sin(t * 4)
			end
		end,
	}
end

-- Куда допрыгнет робот на пружине: через одну или две клетки прямо, где свободно. Клетка сразу впереди должна быть стеной,
-- иначе прыгать незачем, но и тогда прыжок вперёд уносит от погони.
function ChaseGadgets.leap(x: number, z: number, yaw: number): (number?, number?)
	local i, j = Chase.cell(x, z)
	local fx, fz = -math.sin(yaw), -math.cos(yaw)
	local ways = { { math.sign(fx), 0, math.abs(fx) }, { 0, math.sign(fz), math.abs(fz) } }
	table.sort(ways, function(a, b)
		return a[3] > b[3]
	end)
	for _, way in ways do
		for _, far in { 2, 3 } do
			local a, b = i + way[1] * far, j + way[2] * far
			if way[3] > 0.2 and a > 0 and a < Chase.N - 1 and b > 0 and b < Chase.N - 1 and Chase.open(a, b) then
				return Chase.world(a, b)
			end
		end
	end
	return nil, nil
end

return ChaseGadgets
