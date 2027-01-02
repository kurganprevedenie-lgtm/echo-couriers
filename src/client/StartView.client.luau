-- Стартовые ворота на вид (klarik9107): вырастают за машиной в начале поездки, лампочек горит столько, какая это поездка,
-- на последней ворота золотые. Числа src/shared/StartGate.luau, модели GateModels.luau. Main не трогаем: старт узнаём по месту машины.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Pace = require(Shared:WaitForChild("Pace"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local StartGate = require(Shared:WaitForChild("StartGate"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))
local GateModels = require(script.Parent:WaitForChild("GateModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, move, turn, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local NEON, PLAIN = Enum.Material.Neon, Enum.Material.SmoothPlastic
local GOLD, OFF = rgb(255, 208, 92), rgb(70, 74, 98)
local W = StartGate.WIDE

local folder = Instance.new("Folder")
folder.Name = "StartGate"
type Gate = { body: PetModel.Body, at: CFrame, bulbs: { BasePart }, lights: { BasePart }, color: Color3, lit: number, shown: number, age: number, left: number?, x: number, z: number }
local gate: Gate? = nil
local id, look = "", 0
local pace, weak = Pace.new(), false
local me: BasePart? = nil
local echoes = 0
local last = Vector3.zero

local function clear()
	if gate then
		gate.body.model:Destroy()
		gate = nil
	end
end

local function open(route: number)
	clear()
	local r = Level.routes[route]
	local style = GateModels[id]
	local total = #Level.routes
	local final = route == total
	local body = PetModel.make("StartGate", function(k)
		style.post(k, -1)
		style.post(k, 1)
		style.bar(k)
		style.top(k)
		k.g("left")
		k.box(-W / 2 - 0.1, 1.5, 0, W - 0.5, 2.4, 0.2, style.leaf)
		k.g("right")
		k.box(W / 2 + 0.1, 1.5, 0, W - 0.5, 2.4, 0.2, style.leaf)
		k.g("bulb")
		for i = 1, total do
			k.egg((i - (total + 1) / 2) * math.min(5.6 / total, 0.7), 4.4, -0.56, 0.42, 0.42, 0.3, OFF)
		end
		k.g("light")
		for row = 1, if weak then 0 else StartGate.ROWS do
			k.both(function(s)
				k.egg(s * W, 0.2, -StartGate.BACK - 1 - row * 2.2, 0.6, 0.4, 0.6, OFF)
			end)
		end
	end)
	body.pivots = { left = V(-W + 0.35, 0, 0), right = V(W - 0.35, 0, 0) }
	local c = StartGate.colors[id]
	local bulbs, lights = {}, {}
	for _, piece in body.pieces do
		piece.part.CastShadow = false
		if piece.group == "bulb" then
			table.insert(bulbs, piece.part)
		elseif piece.group == "light" then
			table.insert(lights, piece.part)
		elseif final and piece.group == "body" then
			piece.part.Color = piece.part.Color:Lerp(GOLD, 0.65) -- последняя поездка смены
		end
	end
	gate = {
		body = body, at = move(r.sx, 0, r.sz) * turn(0, r.yaw, 0) * move(0, 0, StartGate.BACK), bulbs = bulbs, lights = lights,
		color = if final then GOLD else rgb(c[1], c[2], c[3]), lit = route, shown = 0, age = 0, left = nil, x = r.sx, z = r.sz,
	}
	body.model.Parent = folder
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	dt = math.min(dt, 0.1)
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		clear()
		me = nil
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	if id ~= Level.id then
		id = Level.id
		clear()
		me = nil
	end
	look -= dt
	if look <= 0 or (me and not me.Parent) then
		look = 0.35
		local found: BasePart? = nil
		echoes = 0
		for _, c in world:GetChildren() do
			if c.Name == "Robot" and c:IsA("BasePart") then
				if c:GetAttribute("Echo") then
					echoes += 1
				else
					found = c
				end
			end
		end
		if found ~= me then
			me = found
			last = V(1e5, 0, 1e5) -- новую машину сразу проверяем: не на старте ли она
		end
	end
	local root = me
	if not root then
		clear()
		return
	end
	local p = root.Position
	if (p - last).Magnitude > StartGate.JUMP and #Level.routes > 0 then
		local route = StartGate.route(Level.routes, p.X, p.Z, echoes)
		if route then
			open(route)
		else
			clear()
		end
	end
	last = p
	local g = gate
	if not g then
		return
	end
	local soft = calm()
	g.age += dt
	local grow, shut = StartGate.rise(g.age, soft), 0
	if g.left then
		g.left += dt
		local closed, size = StartGate.leave(g.left)
		if not size then
			clear()
			return
		end
		grow, shut = size, closed
	elseif g.age > StartGate.RISE and (p.X - g.x) ^ 2 + (p.Z - g.z) ^ 2 > StartGate.GONE ^ 2 then
		g.left = 0
	end
	if g.age < StartGate.RISE + 0.1 or g.left then -- стоит и ждёт: детали не двигаем
		local swing = 1.9 * (1 - shut)
		PetModel.place(g.body, g.at, { left = turn(0, -swing, 0), right = turn(0, swing, 0) }, grow)
	end
	local lit = StartGate.bulbs(g.lit, g.age)
	while g.shown < lit do
		g.shown += 1
		local bulb = g.bulbs[g.shown]
		bulb.Color, bulb.Material = g.color, NEON
	end
	for i, light in g.lights do
		local power = if g.left then 0 else StartGate.run((i + 1) // 2, g.age, soft)
		light.Color = OFF:Lerp(g.color, power)
		light.Material = if power > 0.3 then NEON else PLAIN
	end
end)
