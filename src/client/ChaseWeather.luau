-- Погода «Облавы» на экране (klarik9107): капли, снег, листья, лужи, сугробы и туман вокруг робота.
-- Какая погода бывает: ChaseSky.luau. Ничего твёрдого, езду не меняет.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local Places = require(Shared:WaitForChild("ChasePlaces"))
local Sky = require(Shared:WaitForChild("ChaseSky"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local rgb = Color3.fromRGB
local M = Enum.Material
local V = Vector3.new
local CELL = Chase.CELL
local WIDE, DEEP, HIGH = 52, 46, 34 -- коробка с погодой вокруг робота
local PATCHES, NEAR = 14, 62 -- лужи и сугробы: сколько сразу и как далеко

local ChaseWeather = {}

local function part(size: Vector3, color: Color3, alpha: number, material: Enum.Material?, egg: boolean?): Part
	local p = Instance.new("Part")
	p.Size, p.Color, p.Transparency, p.Material = size, color, alpha, material or M.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	if egg then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	return p
end

function ChaseWeather.new(world: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Weather"
	folder.Parent = world

	local sky: Sky.Sky = Sky.list[1]
	type Drop = { part: Part, x: number, z: number, y: number, seed: number }
	local drops: { Drop } = {}
	local rings: { { part: Part, born: number } } = {}
	local cloud: Part? = nil
	local patches: { Part } = {}
	local spots: { CFrame } = {}
	local nextSpots, nextRing, ring = 0, 0, 0
	local slow = 0 -- сколько секунд подряд игра тормозит
	local share = 1 -- какая часть капель видна

	local function set(new: Sky.Sky)
		sky = new
		folder:ClearAllChildren()
		table.clear(drops)
		table.clear(rings)
		cloud = nil
		table.clear(patches)
		table.clear(spots)
		nextSpots, share, slow = 0, 1, 0
		for n = 1, sky.drops do
			local c = sky.color[n % #sky.color + 1]
			local color = rgb(c[1], c[2], c[3])
			local p = if sky.fall == "rain" then part(V(0.16, 4.2, 0.16), color, 0.45, M.Neon)
				elseif sky.fall == "snow" then part(Vector3.one * (0.75 + n % 3 * 0.25), color, 0.1, M.Neon, true)
				else part(V(2, 0.12, 1.2), color, 0, M.SmoothPlastic, true)
			p.Parent = folder
			-- Золотое сечение раскладывает капли ровно и без случайных куч.
			drops[n] = { part = p, x = (n * 0.618 % 1) * 2 * WIDE, z = (n * 0.382 * 7 % 1) * 2 * DEEP, y = (n * 0.271 * 5 % 1) * HIGH, seed = n * 1.7 }
		end
		if sky.wet then
			for n = 1, 10 do
				rings[n] = { part = part(V(1, 0.05, 1), rgb(214, 236, 255), 1, M.Neon, true), born = -9 }
				rings[n].part.Parent = folder
			end
		end
		if sky.wet or sky.drift then
			for n = 1, PATCHES do
				patches[n] = if sky.wet then part(V(8 + n % 3 * 1.6, 0.05, 5 + n % 2 * 1.4), rgb(120, 170, 220), 0.55, M.Glass, true)
					else part(V(CELL * 0.95, 2 + n % 3 * 0.4, 4), rgb(238, 244, 255), 0, M.Snow, true)
			end
		end
		if sky.haze > 0 then -- туман: большие мягкие клубы дыма, почти прозрачные
			local box = part(V(2 * WIDE + 30, 2, 2 * DEEP + 20), rgb(255, 255, 255), 1)
			local puffs = Instance.new("ParticleEmitter")
			puffs.Texture = "rbxasset://textures/particles/smoke_main.dds"
			puffs.Color = ColorSequence.new(rgb(226, 232, 242))
			puffs.Size = NumberSequence.new(16, 30)
			puffs.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.84), NumberSequenceKeypoint.new(1, 1) })
			puffs.Lifetime = NumberRange.new(6, 9)
			puffs.Speed = NumberRange.new(0.5, 2)
			puffs.Rotation = NumberRange.new(0, 360)
			puffs.Rate = sky.haze * 0.7
			puffs.Parent = box
			box.Parent = folder
			cloud = box
		end
	end

	-- Лужи лежат на дороге, сугробы у северных стен. Место зависит только от клетки, поэтому они не прыгают.
	local function lay(x: number, z: number)
		table.clear(spots)
		local ci, cj = Chase.cell(x, z)
		local far = NEAR // CELL + 1
		for i = ci - far, ci + far do
			for j = cj - far, cj + far do
				if #spots == PATCHES or i < 1 or j < 1 or i > Chase.N - 2 or j > Chase.N - 2 then
					continue
				end
				if not Chase.open(i, j) or Chase.depot(i, j) or Places.at(i, j) then
					continue
				end
				local px, pz = Chase.world(i, j)
				local mix = (i * 7 + j * 13) % 5
				if sky.wet and mix < 2 then
					table.insert(spots, CFrame.new(px + mix * 2 - 1, 0.1, pz + (i % 3 - 1) * 1.5) * CFrame.Angles(0, mix + i, 0))
				elseif sky.drift and mix < 3 and not Chase.open(i, j - 1) then
					table.insert(spots, CFrame.new(px, 0.1, pz - CELL / 2 + 0.7))
				end
			end
		end
		for n, p in patches do
			p.Parent = if spots[n] then folder else nil
			if spots[n] then
				p.CFrame = spots[n]
			end
		end
	end

	return {
		set = set,
		update = function(focus: Vector3, dt: number)
			local t = os.clock()
			-- Телефон не успевает: половина капель отдыхает до конца раунда.
			slow = if dt > 1 / 28 then slow + dt else math.max(slow - dt, 0)
			if slow > 3 then
				share = 0.4
			end
			local count = math.floor(#drops * (if calm() then math.min(share, 0.5) else share))
			for n, d in drops do
				if n > count then
					d.part.Parent = nil
					continue
				end
				d.part.Parent = folder
				d.y -= sky.speed * dt
				d.x += sky.wind * dt
				if d.y < 0 then
					d.y += HIGH
				end
				local x, z = Sky.wrap(d.x, focus.X, WIDE), Sky.wrap(d.z, focus.Z, DEEP)
				if sky.fall == "rain" then
					d.part.CFrame = CFrame.new(x, d.y + 1.3, z) * CFrame.Angles(0, 0, sky.wind / sky.speed)
				elseif sky.fall == "snow" then
					d.part.CFrame = CFrame.new(x + math.sin(t + d.seed) * 0.9, d.y, z)
				else
					d.part.CFrame = CFrame.new(x + math.sin(t * 1.3 + d.seed) * 1.6, d.y, z) * CFrame.Angles(math.sin(t * 2 + d.seed), t + d.seed, 0.5)
				end
			end
			if #rings > 0 and t > nextRing then
				nextRing = t + 0.09
				ring = ring % #rings + 1
				rings[ring].born = t
				local a = ring * 2.4 + math.floor(t * 3)
				local r = 6 + (ring * 7 + math.floor(t * 5)) % 26
				rings[ring].part.CFrame = CFrame.new(focus.X + math.cos(a) * r, 0.16, focus.Z + math.sin(a) * r)
			end
			for _, r in rings do
				local k = math.min((t - r.born) / 0.7, 1)
				r.part.Size = V(0.5 + k * 2.4, 0.05, 0.5 + k * 2.4)
				r.part.Transparency = 0.5 + 0.5 * k
			end
			if cloud then
				cloud.CFrame = CFrame.new(focus.X, 7, focus.Z)
			end
			if #patches > 0 and t > nextSpots then
				nextSpots = t + 0.5
				lay(focus.X, focus.Z)
			end
		end,
	}
end

return ChaseWeather
