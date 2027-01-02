-- Дали за краем карты (klarik9107): строит то, что видно вдали, и понемногу двигает: мельницы, корабли, кит, канатная дорога.
-- Что и где, решает src/shared/Far.luau, модели в FarModels.luau. Не твёрдое, на дорогу не заходит.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Far = require(Shared:WaitForChild("Far"))
local PetModel = require(Shared:WaitForChild("PetModel"))
local Pace = require(Shared:WaitForChild("Pace"))
local Eye = require(script.Parent:WaitForChild("Eye"))
local FarModels = require(script.Parent:WaitForChild("FarModels"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local move, turn, sin = CFrame.new, CFrame.Angles, math.sin
local NEAR = 150 -- плюс размер предмета: дальше от места, куда смотрит камера, ничего не двигаем
local LIVE = { spin = true, turn = true, sway = true, bob = true, cart = true, east = true, west = true }

type Thing = { item: Far.Item, body: PetModel.Body, live: boolean, sx: number, sz: number, drawn: boolean }
local folder = Instance.new("Folder")
folder.Name = "Far"
local things: { Thing } = {}
local ground, half, built, clock, turnOf = 0, 102, "", 0, 0
local pace, weak = Pace.new(), false
local seenX, seenZ = 0, 0 -- куда смотрит камера

local function draw(thing: Thing, t: number, fx: number, fz: number)
	local item = thing.item
	local x, z, face = Far.place(item, half, t)
	thing.sx, thing.sz = Far.shift(item, fx, fz)
	thing.drawn = true
	local yaw = item.yaw or 0
	if item.go then -- нос модели справа: по x едет боком к камере, вдоль боковых краёв поворачивается
		local side = item.side == "W" or item.side == "E" or (item.go :: any)[3] ~= nil
		yaw = (if item.still then 0 else (1 - face) / 2 * math.pi) + (if side then -math.pi / 2 else 0)
		if (item.go :: any)[3] and item.side == "N" then
			yaw += math.pi
		end
	end
	local wave = sin(t * 1.1 + x)
	PetModel.place(thing.body, move(x + thing.sx, ground + (item.y or 0), z + thing.sz) * turn(0, yaw, 0), {
		spin = turn(0, 0, -t * 0.7), turn = turn(0, t * 0.25, 0), sway = turn(0, if item.kind == "whale" then wave * 0.25 else 0, if item.kind == "whale" then 0 else wave * 0.07),
		bob = move(0, wave * 0.3, 0),
		cart = move(sin(t * 0.35 + x) * 9.5 * item.size, 0, 0),
		east = move(sin(t * 0.22) * 14 * item.size, 0, 0), west = move(-sin(t * 0.22) * 14 * item.size, 0, 0),
	})
end

local ticket = 0
local function build()
	ticket += 1
	local mine = ticket
	local function late(): boolean -- строим по частям, чтобы телефон не дёргался; карта сменилась: бросаем
		task.wait()
		return mine ~= ticket
	end
	folder:ClearAllChildren()
	table.clear(things)
	built = Level.id
	local map = Far.maps[built]
	if not map then
		return
	end
	ground, half = map.ground, Level.size / 2
	for n, item in map.items do
		if weak and item.small then
			continue
		end
		local body = FarModels.new(item.kind, n, item.size)
		local thing: Thing = { item = item, body = body, live = item.go ~= nil, sx = 0, sz = 0, drawn = false }
		for _, piece in body.pieces do
			thing.live = thing.live or LIVE[piece.group] == true
		end
		draw(thing, clock, 0, 0)
		body.model.Parent = folder
		table.insert(things, thing)
		FarModels.grow(body, function()
			draw(thing, clock, seenX, seenZ)
		end)
		if n % 2 == 0 and late() then
			return
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	clock += math.min(dt, 0.1)
	-- Обычная смена, гонка: дали есть. В меню и на арене босса их не видно.
	local hide = world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") ~= nil
	if hide then
		folder.Parent = nil
		return
	end
	if built ~= Level.id then
		task.spawn(build)
	end
	folder.Parent = workspace
	turnOf += 1
	local eye = workspace.CurrentCamera.CFrame
	local at = eye.Position
	if eye.LookVector.Y < -0.1 then
		at += eye.LookVector * (at.Y / -eye.LookVector.Y)
	end
	if math.abs(at.X) > half + 60 or math.abs(at.Z) > half + 60 then
		return -- сцена с персонажем далеко от карты
	end
	seenX, seenZ = at.X, at.Z
	local high = math.clamp(eye.Position.Y / 52, 1, 4) -- общий план карты: камера высоко, видно всё сразу
	for n, thing in things do
		-- На слабом телефоне каждый предмет двигается через два кадра на третий.
		if weak and (turnOf + n) % 3 ~= 0 then
			continue
		end
		local x, z = Far.place(thing.item, half, clock)
		if (x - at.X) ^ 2 + (z - at.Z) ^ 2 > (NEAR * high + Far.REACH[thing.item.kind] * thing.item.size) ^ 2 then
			continue
		end
		local sx, sz = Far.shift(thing.item, at.X, at.Z)
		local reach = (Far.REACH[thing.item.kind] + 6) * thing.item.size
		if thing.drawn and not Eye.due(if weak then (turnOf + n) // 3 else turnOf + n, x + sx, ground + (thing.item.y or 0) + reach / 2, z + sz, reach) then
			continue
		end
		if thing.live or math.abs(sx - thing.sx) + math.abs(sz - thing.sz) > 0.02 then
			draw(thing, clock, at.X, at.Z)
		end
	end
end)
