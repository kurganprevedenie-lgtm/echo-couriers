-- Эффекты «Облавы»: фары, пыль, след рывка, камера, полёт посылок, грузчики на складе, поимка, салют, звуки и путь на карте.
-- Файл графики (klarik9107). Ничего не решает в игре: только картинка и звук.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Chase = require(Shared:WaitForChild("Chase"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local ChaseParcels = require(script.Parent:WaitForChild("ChaseParcels"))
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local SoundFx = require(script.Parent:WaitForChild("SoundFx"))

local rgb = Color3.fromRGB
local M = Enum.Material
local V = Vector3.new
local GOLD, DARK = rgb(255, 206, 78), rgb(34, 40, 60)
-- Пыль под колёсами: порт, рынок, завод, парк.
local DUST = { rgb(130, 176, 196), rgb(196, 150, 120), rgb(150, 146, 160), rgb(180, 170, 124) }
local FLY = 0.55 -- сколько секунд посылка летит на поддон

local ChaseFx = {}

export type Look = {
	place: CFrame, -- где робот
	speed: number,
	dash: boolean,
	air: boolean, -- летит на пружине
	depot: boolean,
	caught: boolean,
	danger: number, -- 0..1
	dt: number,
}

local function part(parent: Instance?, shape: string, size: Vector3, place: CFrame, color: Color3, material: Enum.Material?, alpha: number?): Part
	local p = Instance.new("Part")
	p.Shape = (Enum.PartType :: any)[shape]
	p.Size, p.CFrame, p.Color = size, place, color
	p.Material, p.Transparency = material or M.SmoothPlastic, alpha or 0
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end

-- Грузчик: маленькая тележка с глазами. Возит коробку от круга сдачи к поддону и обратно.
local function loader(world: Instance, color: Color3): Model
	local m = Instance.new("Model")
	m.Name = "Loader"
	part(m, "Block", V(2.2, 1.1, 2.6), CFrame.new(0, 1, 0), color)
	part(m, "Block", V(1.8, 1.2, 1.2), CFrame.new(0, 2.1, 0.5), rgb(255, 241, 202))
	part(m, "Block", V(1.4, 0.6, 0.1), CFrame.new(0, 2.2, -0.12), DARK)
	for _, s in { -1, 1 } do
		part(m, "Ball", V(0.32, 0.32, 0.32), CFrame.new(s * 0.36, 2.2, -0.2), rgb(120, 240, 255), M.Neon)
		part(m, "Block", V(0.3, 0.2, 1.6), CFrame.new(s * 0.6, 0.6, -1.9), DARK) -- вилы
		for _, z in { -0.8, 0.8 } do
			part(m, "Cylinder", V(0.4, 0.9, 0.9), CFrame.new(s * 1.2, 0.45, z), DARK)
		end
	end
	m.WorldPivot = CFrame.new()
	m.Parent = world
	return m
end

function ChaseFx.new(world: Instance)
	-- Фары: два светлых пятна на дороге впереди. Настоящих ламп нет, телефону так легче.
	local function oval(size: Vector3, color: Color3, alpha: number): Part
		local p = part(world, "Block", size, CFrame.new(), color, M.Neon, alpha)
		local mesh = Instance.new("SpecialMesh") -- овал: цилиндр в Roblox бывает только круглым
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	end
	local beams = {}
	for n = 1, 2 do
		beams[n] = { oval(V(3.4, 0.06, 9), rgb(255, 244, 200), 0.82), oval(V(2, 0.06, 5), rgb(255, 250, 225), 0.72) }
	end

	-- Невидимая точка за роботом: отсюда летит пыль и тянется след рывка.
	local tail = part(world, "Block", V(2.2, 0.2, 0.2), CFrame.new(), GOLD, nil, 1)
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxasset://textures/particles/smoke_main.dds"
	dust.Size = NumberSequence.new(0.8, 2.6)
	dust.Transparency = NumberSequence.new(0.6, 1)
	dust.Lifetime = NumberRange.new(0.35, 0.7)
	dust.Speed = NumberRange.new(1, 3)
	dust.SpreadAngle = Vector2.new(40, 40)
	dust.Rate = 0
	dust.Parent = tail
	local left, right = Instance.new("Attachment"), Instance.new("Attachment")
	left.Position, right.Position = V(-1.1, 0.8, 0), V(1.1, 0.8, 0)
	left.Parent, right.Parent = tail, tail
	local streak = Instance.new("Trail")
	streak.Attachment0, streak.Attachment1 = left, right
	streak.Color = ColorSequence.new(rgb(255, 236, 150), rgb(255, 140, 70))
	streak.Transparency = NumberSequence.new(0.15, 1)
	streak.Lifetime = 0.45
	streak.LightEmission = 0.6
	streak.Enabled = false
	streak.Parent = tail

	local loaders = {}
	for n = 1, 2 do
		loaders[n] = {
			model = loader(world, if n == 1 then rgb(255, 150, 70) else rgb(90, 190, 200)),
			box = ChaseParcels.model("usual", 0.55),
		}
	end

	type Flight = { model: Model, from: Vector3, to: Vector3, age: number }
	local flights: { Flight } = {}
	local landed: ((number) -> ())? = nil
	local zoom, glow = 1, 1
	local party: ((number) -> ())? = nil
	local partyAge = 0
	local beepAt = 0
	local painted = 0

	local function clear()
		for _, f in flights do
			f.model:Destroy()
		end
		table.clear(flights)
		party = nil
		local old = world:FindFirstChild("Fireworks")
		if old then
			old:Destroy()
		end
	end

	return {
		clear = clear,
		-- Фары ярче в дождь и туман: 1 обычные, 1.6 самые яркие.
		lamps = function(k: number)
			glow = k
		end,

		-- Проданный груз летит на поддоны по одной коробке. land(n): сколько коробок ещё в воздухе.
		sell = function(kinds: { string }, from: Vector3, first: number, land: (number) -> ())
			landed = land
			for n, kind in kinds do
				local corner = (first + n - 1) % 4
				local model = ChaseParcels.model(kind, 0.8)
				model:PivotTo(CFrame.new(from))
				model.Parent = world
				table.insert(flights, {
					model = model,
					from = from + V(0, 3 + n, 0),
					to = V(if corner % 2 == 0 then -18 else 18, 3, if corner < 2 then -18 else 18),
					age = -(n - 1) * 0.12,
				})
			end
		end,

		-- Салют над складом после победы.
		win = function()
			party, partyAge = Fireworks.new(world, V(0, 2, -4), { GOLD, rgb(120, 220, 255), rgb(255, 130, 110), rgb(150, 235, 150) }), 0
			SoundFx.cue("victory", 0.35, 1)
		end,

		sold = function(series: number)
			SoundFx.cue("bell", 0.12, 1)
			if series > 1 then -- чем длиннее серия, тем выше звон
				SoundFx.cue("chimes", 0.12, 1 + math.min(series, 8) * 0.07)
			end
		end,
		near = function()
			SoundFx.cue("whoosh", 0.16, 1.25, 0.8)
		end,

		update = function(look: Look)
			local dt = look.dt
			local flat = CFrame.new(look.place.X, 0, look.place.Z) * look.place.Rotation
			for n, beam in beams do
				local s = if n == 1 then -1 else 1
				for k, p in beam do
					p.CFrame = flat * CFrame.new(s * 0.9, 0.36 + 0.03 * k, if k == 1 then -7.4 else -5) * CFrame.Angles(0, -s * 0.08, 0)
					p.Transparency = if look.air then 1 elseif k == 1 then 1 - 0.18 * glow else 1 - 0.28 * glow
				end
			end

			tail.CFrame = flat * CFrame.new(0, 0.4, 1.9)
			local here = Chase.district(Chase.cell(look.place.X, look.place.Z))
			if here ~= painted then
				painted = here
				dust.Color = ColorSequence.new(DUST[here])
			end
			dust.Rate = if look.air or look.depot then 0 else math.clamp((look.speed - 8) * 0.9, 0, 26)
			streak.Enabled = look.dash

			for n = #flights, 1, -1 do
				local f = flights[n]
				f.age += dt
				local k = math.clamp(f.age / FLY, 0, 1)
				local at = f.from:Lerp(f.to, k) + V(0, math.sin(k * math.pi) * 7, 0)
				f.model:PivotTo(CFrame.new(at) * CFrame.Angles(k * 3, k * 4, 0))
				if k == 1 then
					f.model:Destroy()
					table.remove(flights, n)
					if landed then
						landed(#flights)
					end
				end
			end

			-- Грузчики ездят, пока склад близко к камере. Туда с коробкой, обратно пустые.
			if math.abs(look.place.X) < 130 and math.abs(look.place.Z) < 130 then
				for n, l in loaders do
					local t = (os.clock() * 0.16 + n * 0.5) % 2
					local corner = math.floor(os.clock() * 0.08 + n * 0.25) % 2
					local side = if n == 1 then -1 else 1
					local goal = V(side * 13, 0, if corner == 0 then -15 else 15)
					local start = V(side * 8, 0, 0)
					local there = t < 1
					local k = if there then t else 2 - t
					k = k * k * (3 - 2 * k)
					local at = start:Lerp(goal, k)
					local face = if there then goal - start else start - goal
					local place = CFrame.lookAt(at, at + face) * CFrame.new(0, 0.06 * math.abs(math.sin(os.clock() * 12)), 0)
					l.model:PivotTo(place)
					l.box.Parent = if there then world else nil
					l.box:PivotTo(place * CFrame.new(0, 1.2, -2.2))
				end
			end

			if party then
				partyAge += dt
				party(partyAge)
			end

			-- Дрон рядом: тихий писк, чем ближе, тем чаще.
			if look.danger > 0.25 and os.clock() > beepAt then
				beepAt = os.clock() + 1.3 - look.danger
				SoundFx.cue("beep", 0.04 + 0.05 * look.danger, 1.1 + 0.3 * look.danger, 0.25)
			end
		end,

		-- На скорости камера дальше, на складе ближе, при поимке совсем близко.
		camera = function(offset: Vector3, look: Look): Vector3
			local want = if look.caught then (if calm() then 0.85 else 0.5) elseif look.depot then 0.84 else 1 + 0.12 * math.clamp((look.speed - 15) / 25, 0, 1)
			zoom += (want - zoom) * math.min(look.dt * (if look.caught then 6 else 1.8), 1)
			return offset * zoom
		end,
	}
end

-- Весь путь за раунд на мини-карте: точки появляются по порядку, от голубых к золотым.
export type Path = { add: (number, number, number) -> (), show: (boolean, number) -> (), clear: () -> () }
function ChaseFx.path(dot: (number, Color3, number) -> Frame, onMap: (Frame, number, number) -> ()): Path
	local MOST, SECONDS = 220, 3
	local points: { { number } } = {}
	local dots: { Frame } = {}
	local nextAt, gap = 0, 0.5
	local age = 0
	return {
		add = function(t, x, z)
			if t < nextAt then
				return
			end
			nextAt = t + gap
			table.insert(points, { x, z })
			if #points > MOST then -- долгий раунд: оставляем каждую вторую точку
				local thin = {}
				for n = 1, #points, 2 do
					table.insert(thin, points[n])
				end
				points = thin
				gap *= 2
			end
		end,
		show = function(visible, dt)
			age = if visible then age + dt else 0
			local count = if visible then math.min(math.floor(age / SECONDS * #points), #points) else 0
			for n = 1, math.max(count, #dots) do
				if n <= count and not dots[n] then
					dots[n] = dot(3, Color3.new(1, 1, 1), 3)
				end
				local d = dots[n]
				if n <= count and not d.Visible or n == count then
					d.BackgroundColor3 = rgb(110, 210, 255):Lerp(GOLD, n / #points)
					onMap(d, points[n][1], points[n][2])
				end
				d.Visible = n <= count
			end
		end,
		clear = function()
			table.clear(points)
			nextAt, gap = 0, 0.5
			for _, d in dots do
				d.Visible = false
			end
		end,
	}
end

return ChaseFx
