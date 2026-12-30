-- Битва с боссом в конце смены (klarik9107): тревога, появление, бой в три фазы, финал. Включает Main после последней доставки.
-- Правила в BossRules, как победить каждого в BossWays (предметы рисует BossThings), список боссов в BossList, модели в shared/Bosses, появления в BossEntry.
-- Проиграть смену здесь нельзя: монеты и звёзды уже начислены, босса можно пропустить.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Driving = require(Shared:WaitForChild("Driving"))
local Level = require(Shared:WaitForChild("Level"))
local List = require(Shared:WaitForChild("BossList")) :: any
local Rules = require(Shared:WaitForChild("BossRules"))
local Ways = require(Shared:WaitForChild("BossWays")) :: any
local Kit = require(Shared:WaitForChild("BossKit"))
local Pace = require(Shared:WaitForChild("Pace"))
local Entry = require(script.Parent:WaitForChild("BossEntry"))
local Fx = require(script.Parent:WaitForChild("BossFx"))
local Things = require(script.Parent:WaitForChild("BossThings"))
local Gifts = require(script.Parent:WaitForChild("BossGifts"))
local Hud = require(script.Parent:WaitForChild("BossHud"))
local Sound = require(script.Parent:WaitForChild("BossSounds"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local Fireworks = require(script.Parent:WaitForChild("Fireworks"))
local Pad = require(script.Parent:WaitForChild("Pad"))
local Extras = require(script.Parent:WaitForChild("BossExtras"))
local Show = require(Shared:WaitForChild("BossShow"))
local calm = require(script.Parent:WaitForChild("ChaseCalm"))

local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, pi, clamp = math.sin, math.cos, math.pi, math.clamp
local ALARM, ROAR, BACK = 1.5, 2.1, 0.9 -- тревога, рёв с именем, возврат камеры к машине
local WIN = 10.5 -- финал
local GREEN = Color3.fromRGB(96, 255, 176)

local BossMode = { active = false }
BossMode.state = "" -- intro | fight | break | lost | won: для стенда и проверок
local run: any = nil
Players.LocalPlayer:SetAttribute("Bosses", true) -- битвы включены: можно показывать предвестников

local lighten: (any, boolean) -> ()
local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end
local function smooth(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function turnTo(a: number, b: number): number
	return (b - a + pi) % (2 * pi) - pi
end

-- Откуда снимать появление: где от босса до камеры меньше всего стен, лучше с юга.
local function openSide(arena: Rules.Arena): number
	local best, value = 0, -math.huge
	for i = 0, 15 do
		local a = i * pi / 8
		local v = -math.abs(turnTo(a, 0)) * 2.4
		for r = 12, 40, 4 do
			local x, z = arena.x + sin(a) * r, arena.z + cos(a) * r
			v -= if Level.blocked(x, z, 1) then 1.5 else 0
			v -= if math.max(math.abs(x), math.abs(z)) > Level.size / 2 then 1.5 else 0
		end
		if v > value then
			best, value = a, v
		end
	end
	return best
end

-- Босс большой: дома и кусты прямо под ним на время битвы прячем. Возвращает список для возврата.
local function clearing(arena: Rules.Arena, skip: Instance): { BasePart }
	local hidden = {}
	for _, p in workspace:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local at, size = p.Position, p.Size
			local reach = math.min(math.max(size.X, size.Z), 14) * 0.3
			if at.Y + size.Y / 2 > 0.7 and math.max(size.X, size.Z) < 60 and Rules.far(at.X, at.Z, arena.x, arena.z) < 9.5 + reach and not p:IsDescendantOf(skip) and p.Name ~= "Robot" and not p:FindFirstAncestor("Robot") then
				p.LocalTransparencyModifier = 1
				table.insert(hidden, p)
			end
		end
	end
	return hidden
end

-- given: world, player, robots (эхо), place(robot, x, z, yaw, hop, ghost), ride, x, z, done()
function BossMode.start(given: any)
	BossMode.stop()
	local boss = List[Level.id]
	if not boss then
		given.done()
		return
	end
	Level.tick(0) -- ледокол, самолёты и лава замирают: место битвы посчитано для этого часа
	local arena = Rules.arena()
	local folder = Instance.new("Folder")
	folder.Name = "BossArena"
	folder.Parent = given.world
	local rig: any = Kit.get(Level.id)
	rig.model.Parent = folder
	local side = openSide(arena)
	local r: any = {
		given = given, boss = boss, arena = arena, folder = folder, rig = rig, fx = Fx.new(folder, arena, boss), hud = Hud.new(boss, Ways[Level.id].need),
		hidden = {}, side = side, yaw = side + pi, time = 0, stage = "alarm", since = 0, tries = Rules.HEARTS,
		body = { x = given.x, z = given.z, yaw = 0, speed = 0, ride = given.ride },
		seats = Rules.seats(arena, #given.robots), links = {}, touches = {}, usesTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
		pose = { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 },
		windTo = 0, windAt = 0, jawTo = 0, angle = side, flying = {}, helped = 0, bumpAt = 0, tipUntil = 0,
		root = C(arena.x, -120, arena.z), pace = Pace.new(), weak = false,
	}
	r.extras = Extras.new(r)
	r.things = Things.new(r.fx, arena, Ways.secret[Level.id] == true)
	run = r
	BossMode.active, BossMode.state = true, "intro"
	Kit.mood(rig, 1)
	Kit.pose(rig, r.root, r.pose)

	-- граница арены и круг под боссом
	local a, b = rgb(boss.a), rgb(boss.b)
	r.fence = {}
	for i = 1, 44 do
		local angle = i * 2 * pi / 44
		local p = r.fx.part("Block", V(4.2, 0.35, 0.7), C(arena.x + sin(angle) * (arena.r + 2.4), 0.6, arena.z + cos(angle) * (arena.r + 2.4)) * A(0, angle, 0), if i % 2 == 0 then a else b, 1)
		table.insert(r.fence, p)
		if i % 4 == 0 then
			table.insert(r.fence, r.fx.part("Block", V(0.8, 5, 0.8), C(arena.x + sin(angle) * (arena.r + 2.4), 2.5, arena.z + cos(angle) * (arena.r + 2.4)) * A(0, angle, 0), a, 1))
		end
	end
	r.pad = r.fx.disc(arena.x, arena.z, 9.6, Color3.fromRGB(34, 30, 48), 1, 0.3)
	r.pad.Material = Enum.Material.SmoothPlastic
	r.shield = r.fx.part("Ball", V(6.4, 6.4, 6.4), C(0, -90, 0), Color3.fromRGB(255, 236, 150), 0.7)

	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "BossTone"
	tone.Parent = Lighting
	r.tone = tone

	local function press(input: InputObject)
		return input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Touch or Pad.is(input)
	end
	table.insert(r.links, UserInputService.InputBegan:Connect(function(input, processed)
		if processed or run ~= r or not press(input) then
			return
		end
		r.usesTouch = input.UserInputType == Enum.UserInputType.Touch
		if r.usesTouch then
			r.touches[input] = if input.Position.X < workspace.CurrentCamera.ViewportSize.X / 2 then 1 else -1
		end
		local key = input.KeyCode
		if r.stage == "alarm" or r.stage == "enter" or r.stage == "roar" then
			if r.time > 0.8 and (not Pad.is(input) or Pad.isSkip(input)) then
				r.skip = true
			end
		elseif r.stage == "lost" then
			if key == Enum.KeyCode.R or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA then
				r.answer = "again"
			elseif key == Enum.KeyCode.ButtonB or key == Enum.KeyCode.Backspace then
				r.answer = "go"
			end
		elseif r.stage == "won" then
			if r.since > 5 then
				r.skip = true
			end
		elseif key == Enum.KeyCode.Space or key == Enum.KeyCode.ButtonX then
			BossMode.dash()
		elseif key == Enum.KeyCode.W or key == Enum.KeyCode.Up then
			if Driving.pressDash(r.body, os.clock()) then
				r.dashed = true
			end
		end
	end))
	table.insert(r.links, UserInputService.InputEnded:Connect(function(input)
		r.touches[input] = nil
	end))
	table.insert(r.links, UserInputService.WindowFocusReleased:Connect(function()
		table.clear(r.touches)
	end))
	table.insert(r.links, r.hud.dash.Activated:Connect(function()
		BossMode.dash()
	end))
	table.insert(r.links, r.hud.again.Activated:Connect(function()
		r.answer = "again"
	end))
	table.insert(r.links, r.hud.go.Activated:Connect(function()
		r.answer = "go"
	end))
	Sound.cue("shipHorn", 0.4, 1.3, 1.4)
end

-- Рывок одной кнопкой: пробел, X на геймпаде или кружок на экране.
function BossMode.dash()
	local r = run
	if r and r.stage == "fight" then
		r.body.dashTap = nil
		Driving.pressDash(r.body, os.clock())
		if Driving.pressDash(r.body, os.clock()) then
			r.dashed = true
		end
	end
end

function BossMode.stop()
	local r = run
	run = nil
	BossMode.active, BossMode.state = false, ""
	if not r then
		return
	end
	for _, link in r.links do
		link:Disconnect()
	end
	if r.finishEntry then
		r.finishEntry()
	end
	for _, p in r.hidden do
		p.LocalTransparencyModifier = 0
	end
	Sound.stop()
	r.hud.destroy()
	r.tone:Destroy()
	r.folder:Destroy()
	workspace.CurrentCamera.FieldOfView = 70
end

-- Для стенда tests/stand: бот смотрит, что происходит.
function BossMode.peek(): any
	return run
end

local function stage(r: any, name: string)
	r.stage, r.since = name, 0
	BossMode.state = if name == "alarm" or name == "enter" or name == "roar" or name == "back" then "intro" else name
end

local function seatEchoes(r: any, hop: (number) -> number)
	for i, robot in r.given.robots do
		local s = r.seats[i]
		r.given.place(robot, s.x, s.z, math.atan2(s.x - r.arena.x, s.z - r.arena.z), hop(i), true)
	end
end

local function beginFight(r: any, phase: number)
	local f = Rules.new(r.arena, r.boss.plan, Ways[Level.id], r.tries)
	f.phase = phase
	f.facing = r.angle
	r.fight = f
	r.body = { x = r.arena.start.x, z = r.arena.start.z, yaw = r.arena.yaw, speed = 0, ride = r.given.ride }
	r.hud.lost(false, false, 0)
	r.hud.shout("В БОЙ!", nil, 1.3)
	r.things.clear()
	r.tip = r.boss.how
	r.tipUntil = r.time + 9
	r.lastTake = r.time
	Kit.mood(r.rig, phase)
	Sound.tempo(0.9 + phase * 0.12)
	stage(r, "fight")
end

-- Броня фазы разлетается кусками.
local function shed(r: any, phase: number)
	for _, g in Kit.armor(r.rig, phase) do
		g.gone = true
		for i, p in g.parts do
			local at = g.now * g.offsets[i]
			local from = V(at.X - r.arena.x, 0, at.Z - r.arena.z)
			local away = if from.Magnitude > 0.5 then from.Unit else V(0, 0, 1)
			table.insert(r.flying, { part = p, at = at, v = away * (14 + i % 5 * 4) + V(0, 20 + i % 4 * 5, 0), spin = V(i % 3 - 1, i % 2, (i + 1) % 3 - 1) * 5, born = r.time })
		end
	end
end
local function fly(r: any, dt: number)
	for i = #r.flying, 1, -1 do
		local q = r.flying[i]
		local age = r.time - q.born
		if age > 2.4 then
			q.part.Transparency = 1
			q.part.CFrame = C(r.arena.x, -150, r.arena.z)
			table.remove(r.flying, i)
		else
			q.v -= V(0, 60 * dt, 0)
			local at = q.at.Position + q.v * dt
			if at.Y < 0.8 then
				at = V(at.X, 0.8, at.Z)
				q.v = V(q.v.X * 0.6, math.abs(q.v.Y) * 0.4, q.v.Z * 0.6)
				q.spin *= 0.7
			end
			q.at = (q.at - q.at.Position) * A(q.spin.X * dt, q.spin.Y * dt, q.spin.Z * dt) + at
			q.part.CFrame = q.at
			q.part.Transparency = clamp(age - 1.4, 0, 1)
		end
	end
end

-- Слабый телефон: мелкие детали босса не видны и без теней. Глаза и огоньки остаются.
lighten = function(r: any, weak: boolean)
	for _, g in r.rig.groups do
		for _, p in g.parts do
			local size = math.max(p.Size.X, p.Size.Y, p.Size.Z)
			if Pace.tiny(size, p.Material == Enum.Material.Neon) then
				p.LocalTransparencyModifier = if weak then 1 else 0
			elseif weak then
				p.CastShadow = false
			end
		end
	end
end

-- Злость видно издалека: со второй фазы над головой пар, в третьей его вдвое больше, а круг под боссом краснеет.
local function rage(r: any, phase: number, dt: number)
	r.heat = (r.heat or 0) + ((phase - 1) / 2 - (r.heat or 0)) * (1 - math.exp(-2 * dt))
	r.pad.Color = Color3.fromRGB(34, 30, 48):Lerp(rgb(r.boss.a), r.heat * (0.4 + 0.12 * sin(r.time * 5)))
	if not r.puffs then
		r.puffs = {}
		for i = 1, 8 do
			r.puffs[i] = r.fx.part("Ball", V(1, 1, 1), C(0, -90, 0), Color3.fromRGB(240, 236, 244):Lerp(rgb(r.boss.dust), 0.35), 1, Enum.Material.SmoothPlastic)
		end
	end
	local count = if r.weak then 0 elseif phase >= 3 then 8 elseif phase == 2 then 4 else 0
	local top = r.root * V(0, r.boss.height * 0.86, 0)
	for i, p in r.puffs do
		if i > count then
			p.Transparency = 1
			continue
		end
		local u = (r.time * 0.9 + i * 0.37) % 1
		local side = if i % 2 == 0 then 1 else -1
		local out = r.root:VectorToWorldSpace(V(side * (2.6 + u * 5), 0, 0))
		p.Size = V(1, 1, 1) * (0.8 + u * 2.4)
		p.CFrame = C(top + out + V(0, u * 4.5, 0))
		p.Transparency = 0.25 + u * 0.75
	end
end

local function steer(r: any): number
	local turn = Pad.turn()
	if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Left) then
		turn += 1
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) or UserInputService:IsKeyDown(Enum.KeyCode.Right) then
		turn -= 1
	end
	return turn
end

local function drive(r: any, dt: number)
	local turn, left, right = steer(r), false, false
	for _, s in r.touches do
		left = left or s == 1
		right = right or s == -1
	end
	local brake = UserInputService:IsKeyDown(Enum.KeyCode.S) or UserInputService:IsKeyDown(Enum.KeyCode.Down) or Pad.brake() or (left and right)
	if left ~= right then
		turn += if left then 1 else -1
	end
	local gas = r.usesTouch or UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up) or Pad.gas()
	local body, rest = r.body, math.min(dt, 0.1)
	while rest > 0 and r.stage == "fight" do
		local step = math.min(rest, Config.MaxStep)
		rest -= step
		local px, pz = body.x, body.z
		if Driving.step(body, turn, brake, step, not gas) and r.time - r.bumpAt > 0.6 then
			r.bumpAt = r.time
			Sound.cue("thud", 0.25, 1)
		end
		Rules.hold(r.arena, body, px, pz)
		Rules.step(r.fight, body, step)
		BossMode.events(r)
	end
	if r.dashed then
		r.dashed = false
		Sound.cue("whoosh", 0.4, 1.2, 0.8)
		Effects.burst(r.fx.folder, V(body.x + sin(body.yaw) * 2, 0.6, body.z + cos(body.yaw) * 2), { Color = Color3.fromRGB(239, 193, 139), Material = Enum.Material.SmoothPlastic }, 6)
	end
end

local TIPS = {
	slam = "Метка на полу? Уезжай из круга!", rain = "Сверху падает! Смотри на метки", beam = "Уйди с полосы: сейчас будет луч",
	sweep = "Луч поедет по кругу: убегай или проскочи рывком", wave = "Кольцо! Проезжай по зелёным кружкам", roll = "Проскочи между шарами",
	hunt = "За тобой гонятся: сделай рывок", pool = "В лужу не заезжай, она скоро высохнет",
}
-- Звуки и слова механик: звук, громкость, скорость, секунды, надпись, цвет.
local RED = Color3.fromRGB(255, 74, 92)
local NOTES: { [string]: { any } } = {
	grab = { "ratchet", 0.4, 1.3, 0.5 }, magnetWarn = { "beep", 0.4, 0.8, 0.5, "МАГНИТ!", RED }, magnetOn = { "spaceHum", 0.6, 1.6, 2 },
	ratchet = { "ratchet", 0.45, 1, 0.4 }, bite = { "claws", 0.3, 0.8, 0.6 }, ouch = { "spring", 0.6, 1.3, 0.8, "ОЙ, КОЛЕТСЯ!", GREEN },
	lamp1 = { "chimes", 0.4, 0.8, 0.7 }, lamp2 = { "chimes", 0.4, 1, 0.7 }, lamp3 = { "chimes", 0.4, 1.2, 0.7 }, lamp4 = { "chimes", 0.4, 1.4, 0.7 },
	lampGo = { "beep", 0.35, 1.3, 0.4, "ТЕПЕРЬ ТЫ!", GREEN }, wrong = { "horn", 0.35, 0.7, 0.8, "НЕ ТО!", RED },
	caw = { "wings", 0.6, 1.2, 1.2 }, kick = { "thud", 0.4, 1.3, 0.5 }, tick = { "ratchet", 0.3, 1.8, 0.15 }, miss = { "bell", 0.3, 0.6, 1, "МИМО!", RED },
	clink = { "pan", 0.4, 1.7, 0.6, "НУЖЕН РЫВОК!", RED }, drum = { "thud", 0.7, 0.9, 0.5 }, rope = { "reel", 0.4, 1.2, 0.8 }, snap = { "spring", 0.5, 0.6, 0.8, "ЛОПНУЛА!", RED },
	vents = { "burner", 0.4, 0.9, 1.4 }, plug = { "suction", 0.5, 0.9, 0.6 }, caught = { "partyHorn", 0.35, 1.2, 0.8, "ПОЙМАЛ!", GREEN },
	rabbit = { "musicBox", 0.4, 1.2, 1.6 }, swap = { "whoosh", 0.25, 1.4, 0.5 }, choose = { "beep", 0.35, 1.3, 0.4, "ГДЕ КРОЛИК?", GREEN }, found = { "applause", 0.35, 1.1, 1.4 },
}
local learned: { [string]: boolean } = {} -- подсказку про каждую атаку показываем один раз за игру

function BossMode.events(r: any)
	local f = r.fight
	for _, e in f.events do
		r.extras.event(e)
		if e.kind == "attack" then
			r.fx.attack(e.attack)
			if e.attack.kind ~= r.lastKind or r.time > r.windAt then
				r.lastKind = e.attack.kind
				r.windTo, r.windAt = 1, r.time + (e.attack.hit - f.clock)
				if not learned[e.attack.kind] and r.time > r.tipUntil then
					learned[e.attack.kind] = true
					r.tip, r.tipUntil = TIPS[e.attack.kind], r.time + 3.2
				end
			end
		elseif e.kind == "strike" then
			r.fx.strike(e.attack)
			r.windTo, r.jawTo = -0.35, 1
			local kind = e.attack.kind
			if kind == "beam" or kind == "sweep" then
				Sound.cue("thruster", 0.35, 1.3, 1.2)
			elseif kind == "wave" then
				Sound.cue("boom", 0.4, 0.8, 1.4)
			else
				Sound.cue("thud", if kind == "slam" then 0.6 else 0.3, 0.7)
			end
		elseif e.kind == "gone" then
			r.fx.gone(e.attack)
		elseif e.kind == "note" then
			local n = NOTES[e.note]
			if n then
				Sound.cue(n[1], n[2], n[3], n[4])
				if n[5] then
					r.hud.shout(n[5], n[6], 1.1)
				end
			end
		elseif e.kind == "take" then
			r.lastTake = r.time
			r.things.take(e.x, e.z)
			r.fx.bolt(V(e.x, 2.6, e.z), Rules.FLY, true)
			Effects.pop(r.fx.folder, V(e.x, 0.6, e.z), GREEN)
			r.dance = if Level.id == "aul" then 1.6 else 0
			Sound.cue("spark", 0.4, 1.1, 0.8)
			-- Два ближайших по очереди эхо помогают.
			for _ = 1, math.min(2, #r.seats) do
				r.helped = r.helped % #r.seats + 1
				local s = r.seats[r.helped]
				r.fx.bolt(V(s.x, 3, s.z), Rules.FLY + 0.1, false)
			end
		elseif e.kind == "bolt" then
			Sound.cue("boom", 0.3, 1.5, 0.9)
		elseif e.kind == "hurt" then
			Effects.burst(r.fx.folder, V(e.x, 1.5, e.z), { Color = Color3.fromRGB(255, 206, 78), Material = Enum.Material.SmoothPlastic }, 9)
			r.fx.jolt(1)
			r.flash = 0.3
			Sound.cue("spring", 0.5, 0.8, 0.8)
		elseif e.kind == "break" then
			stage(r, "break")
			r.hud.shout("ЭХО, ЗАЛП!", GREEN, 1.8)
			r.salvo = 0
		elseif e.kind == "won" then
			stage(r, "won")
			Players.LocalPlayer:SetAttribute("BossFriend_" .. Level.id, true) -- теперь он живёт на карте: BossGuest.client.luau
			r.salvo = 0
			r.hud.shout("ПОСЛЕДНИЙ ЗАЛП!", GREEN, 1.8)
			Kit.mood(r.rig, 3)
		elseif e.kind == "lost" then
			stage(r, "lost")
			r.tries = math.min(r.tries + 1, Rules.MAX_HEARTS)
			r.hud.lost(true, f.hp == 1 or f.phase == Rules.PHASES, r.tries)
			r.answer = nil
			Sound.cue("horn", 0.4, 0.6, 1.4)
		end
	end
	table.clear(f.events)
end

-- Все эхо стреляют в босса по очереди.
local function salvo(r: any, t: number, times: number)
	local want = math.floor(clamp(t, 0, 1.6) / 1.6 * times)
	while r.salvo < want do
		r.salvo += 1
		local s = r.seats[(r.salvo - 1) % math.max(#r.seats, 1) + 1] or r.body
		r.fx.bolt(V(s.x, 3, s.z), 0.6, true)
		if r.salvo % 3 == 1 then
			Sound.cue("rocket", 0.3, 1.2, 1)
		end
	end
end

local function enter(r: any)
	stage(r, "enter")
	r.hidden = clearing(r.arena, r.folder)
	r.pad.Transparency = 0
	local base = C(r.arena.x, 0, r.arena.z) * A(0, r.side + pi, 0)
	r.base = base
	-- Что доступно появлению.
	r.entry, r.finishEntry = Entry.new(r.boss.entry, {
		arena = r.arena, base = base, yaw = r.side + pi, rig = r.rig, boss = r.boss, fx = r.fx,
		sound = function(name: string, volume: number, speed: number)
			Sound.cue(name, volume, speed)
		end,
		burst = function(at: Vector3, color: Color3, count: number)
			Effects.burst(r.fx.folder, base * at, { Color = color, Material = Enum.Material.SmoothPlastic }, count)
		end,
		flash = function(power: number)
			r.flash = power
		end,
	})
	for _, p in r.fence do
		p.Transparency = 0.25
	end
	Sound.music(#Level.id)
	Sound.tempo(0.85)
end

local function camera(r: any, eye: Vector3, focus: Vector3, speed: number, dt: number)
	local k = if speed <= 0 then 1 else 1 - math.exp(-speed * dt)
	r.eye = if r.eye then r.eye:Lerp(eye, k) else eye
	r.focus = if r.focus then r.focus:Lerp(focus, k) else focus
	local s = r.fx.shake
	local shift = V(sin(r.time * 47) * s, cos(r.time * 41) * s, sin(r.time * 37) * s) * 0.7
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.lookAt(r.eye + shift, r.focus + shift * 0.6)
end

-- В бою камера за машиной и смотрит на босса: он никогда не закрывает дорогу.
local function fightView(r: any): (Vector3, Vector3)
	local at = V(r.body.x, 0, r.body.z)
	local middle = V(r.arena.x, 0, r.arena.z)
	local back = V(sin(r.angle), 0, cos(r.angle))
	local far = (at - middle).Magnitude
	-- Дом между камерой и машиной: камера подъезжает и смотрит почти сверху.
	local wall = 0
	for i = 1, 5 do
		wall += if Level.blocked(at.X + back.X * i * 3, at.Z + back.Z * i * 3, 1) then 1 else 0
	end
	r.steep = (r.steep or 0) + (math.min(wall / 2, 1) - (r.steep or 0)) * 0.06
	local eye = at + back * (25 + far * 0.1 - 17 * r.steep)
	-- За краем карты стоят бортики и скалы: камера туда не выходит, а поднимается выше.
	local edge = Level.size / 2 - 4
	local inside = V(clamp(eye.X, -edge, edge), 0, clamp(eye.Z, -edge, edge))
	return inside + V(0, 41 + r.steep * 7 + far * 0.12 + (eye - inside).Magnitude * 0.6, 0), at:Lerp(middle, 0.36) + V(0, 4, 0)
end

local function finale(r: any, dt: number)
	local t, p = r.since, r.pose
	local base = C(r.arena.x, 0, r.arena.z) * A(0, r.yaw, 0)
	salvo(r, t, 12)
	p.dizzy = smooth(t / 1.2) * (1 - smooth((t - 4) / 0.8))
	p.tense = 1 - smooth((t - 1.6) / 0.6)
	p.happy = smooth((t - 6.2) / 0.7)
	p.jaw = if t < 2.4 then 0.7 else 0.12 + 0.12 * sin(t * 9) * (if t > 6 then 1 else 0)
	p.look, p.nod, p.wind = 0, 0, 0
	p.speed = 1
	if t > 1.8 and not r.zap then -- помехи вылетают из головы тёмным облачком и лопаются
		r.zap = {}
		Sound.roar(r.boss.roar, 0.8)
		r.fx.roar(12)
		r.fx.jolt(1.2)
		for i = 1, 9 do
			r.zap[i] = r.fx.part("Ball", V(1, 1, 1) * (3 + i % 3), C(0, -90, 0), if i % 3 == 0 then Color3.fromRGB(255, 60, 90) else Color3.fromRGB(44, 36, 62), 0.1, Enum.Material.SmoothPlastic)
		end
	end
	if r.zap then
		local u = clamp((t - 1.8) / 1.7, 0, 1)
		for i, q in r.zap do
			local a = i * 2.4 + t * 7
			q.CFrame = C(r.arena.x + sin(a) * 2.6, 20 + u * 16 + sin(i) * 2, r.arena.z + cos(a) * 2.6)
			q.Transparency = if u >= 1 then 1 else 0.1
		end
		if u >= 1 and not r.popped then
			r.popped = true
			Effects.pop(r.fx.folder, V(r.arena.x, 34, r.arena.z), GREEN)
			Effects.burst(r.fx.folder, V(r.arena.x, 34, r.arena.z), { Color = Color3.fromRGB(44, 36, 62), Material = Enum.Material.SmoothPlastic }, 10)
			Kit.mood(r.rig, 0)
			Sound.cue("chimes", 0.6, 1)
		end
	end
	rage(r, 1, dt)
	-- посылка летит от машины к боссу и открывается
	local front = base * V(0, 0, -14)
	if t > 3.9 and not r.box then
		r.box = Kit.build("BossGift", function(k)
			k.group("box", nil, 0, 0, 0)
			k.box(0, 2, 0, 5, 4, 5, Color3.fromRGB(214, 160, 100))
			k.box(0, 2, 0, 5.1, 4.1, 0.9, GREEN)
			k.box(0, 2, 0, 0.9, 4.1, 5.1, GREEN)
			k.group("lid", nil, 0, 4, 0)
			k.box(0, 4.3, 0, 5.5, 0.9, 5.5, Color3.fromRGB(232, 184, 124))
			k.box(0, 4.35, 0, 5.6, 0.9, 1, GREEN)
			k.box(0, 4.35, 0, 1, 0.9, 5.6, GREEN)
			k.both(function(s)
				k.egg(s * 1.1, 5.5, 0, 2.4, 1.4, 1, GREEN, nil, 0, 0, s * 24)
			end)
		end)
		r.box.model.Parent = r.fx.folder
		Sound.cue("whoosh", 0.5, 0.8, 1)
	end
	if r.box then
		local u = smooth((t - 3.9) / 1.2)
		local from = V(r.body.x, 3, r.body.z)
		local at = from:Lerp(front, u) + V(0, sin(u * pi) * 13, 0)
		local open = smooth((t - 5.5) / 0.5)
		r.box.by.lid.extra = C(0, open * 9 - open * open * 3, open * 5) * A(open * 3, 0, 0)
		Kit.pose(r.box, C(at) * A(0, r.yaw + (1 - u) * 7, 0), { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 })
		if t > 5.5 and not r.opened then
			r.opened = true
			r.gift = Gifts.get(Level.id)
			r.gift.model.Parent = r.fx.folder
			Sound.cue("victory", 0.5, 1, 3)
			Effects.pop(r.fx.folder, front + V(0, 4, 0), Color3.fromRGB(255, 206, 78))
			for i = 1, 3 do
				Effects.burst(r.fx.folder, front + V(0, 5, 0), { Color = ({ GREEN, rgb(r.boss.a), rgb(r.boss.b) })[i], Material = Enum.Material.SmoothPlastic }, 7)
			end
			r.hud.won(true)
			r.salute = Fireworks.new(r.fx.folder, V(r.arena.x, 24, r.arena.z), { rgb(r.boss.a), rgb(r.boss.b), GREEN, Color3.fromRGB(255, 206, 78) })
			r.saluteAt = t
			for _, q in r.fence do
				q.Color = GREEN
			end
		end
	end
	if r.gift then -- подарок поднимается из коробки и медленно крутится
		local u = smooth((t - 5.5) / 0.8)
		local face = math.atan2(r.eye.X - front.X, r.eye.Z - front.Z) + pi
		Kit.pose(r.gift, C(front + V(0, 3 + u * 5.5 + sin(t * 2.5) * 0.4, 0)) * A(0, face + (1 - u) * 6 + sin(t * 1.6) * 0.5, 0), { t = 0, jaw = 0, wind = 0, look = 0, nod = 0, dizzy = 0, happy = 0, tense = 0, speed = 1 })
	end
	if r.salute then
		r.salute(t - r.saluteAt)
	end
	r.root = base * Gifts.dance(Level.id, math.max(t - 6.2, 0), p.happy)
	-- камера спереди, медленно объезжает
	local close = Show.close(t) -- победный кадр: лицо крупно, камера сбоку от подарка
	local a = r.side + sin(t * 0.3) * 0.35 + close * 0.6
	local out = V(sin(r.yaw + pi + a - r.side), 0, cos(r.yaw + pi + a - r.side))
	local near = 1 - 0.15 * smooth((t - 2) / 2) - 0.27 * close
	camera(r, V(r.arena.x, 17 + close * 2, r.arena.z) + out * 45 * near, V(r.arena.x, 13 + close * 2, r.arena.z), 3, dt)
	return t >= WIN or r.skip
end

function BossMode.update(dt: number)
	local r = run
	if not r then
		return
	end
	dt = math.min(dt, 0.1)
	r.time += dt
	r.since += dt
	local t, p, f = r.since, r.pose, r.fight
	local view = { letter = 0, alarm = 0, card = 0, fight = false, hp = 0, phase = 1, hearts = 0, max = 0, dash = 1, time = r.time }
	r.flash = math.max((r.flash or 0) - dt * 1.4, 0)
	local dark = 0
	p.t += dt
	p.dizzy, p.happy = 0, 0
	local middle = V(r.arena.x, 0, r.arena.z)
	local front = V(sin(r.side), 0, cos(r.side))
	local ended = false

	if r.skip and (r.stage == "alarm" or r.stage == "enter" or r.stage == "roar") then
		r.skip = false
		if r.stage == "alarm" then
			enter(r)
		end
		if r.finishEntry then
			r.finishEntry()
			r.finishEntry = nil
		end
		r.root = r.base
		stage(r, "back")
		t = 0
	end

	if r.stage == "alarm" then
		view.alarm = 1
		view.letter = smooth(t / 0.4)
		dark = smooth((t - ALARM + 0.35) / 0.3)
		r.fx.jolt(0.3 + t * 0.25)
		local at = V(r.given.x, 0, r.given.z)
		camera(r, at + V(0, 40 - t * 6, 26), at, 0, dt)
		if t >= ALARM then
			enter(r)
			t = 0
		end
	end
	if r.stage == "enter" then
		view.letter = 1
		dark = 1 - smooth(t / 0.4)
		local u = t / Entry.TIME
		r.root = r.entry(math.min(t, Entry.TIME)) or C(r.arena.x, -120, r.arena.z)
		p.look, p.nod, p.jaw, p.wind = 0, 0, 0.1, 0
		p.tense = 1
		local a = r.side + 0.55 * (1 - u) - 0.2
		camera(r, middle + V(sin(a), 0, cos(a)) * (52 - u * 8) + V(0, 25 - u * 5, 0), middle + V(0, 12, 0), 0, dt)
		if t >= Entry.TIME then
			r.finishEntry()
			r.finishEntry = nil
			r.root = r.base
			stage(r, "roar")
			t = 0
		end
	end
	if r.stage == "roar" then
		view.letter = 1
		view.card = clamp((t - 0.25) / 0.35, 0, 1) * (1 - clamp((t - ROAR + 0.2) / 0.2, 0, 1))
		if t > 0.3 and not r.roared then
			r.roared = true
			Sound.roar(r.boss.roar, 1)
			r.fx.roar(11)
			r.fx.jolt(1.6)
		end
		local open = clamp((t - 0.2) * 6, 0, 1) * clamp((ROAR - 0.3 - t) * 4, 0, 1)
		p.jaw = open * (0.85 + 0.15 * sin(t * 40))
		p.nod, p.wind, p.tense = -0.12 * open, open * 0.8, 1
		r.root = r.base
		camera(r, middle + front * (35 - open * 3) + V(0, 13, 0), middle + V(0, 14, 0), 5, dt)
		if t >= ROAR then
			stage(r, "back")
			t = 0
		end
	end
	if r.stage == "back" then
		p.jaw, p.wind, p.nod = p.jaw * 0.9, p.wind * 0.9, 0
		r.body.x, r.body.z, r.body.yaw = r.arena.start.x, r.arena.start.z, r.arena.yaw
		r.angle = math.atan2(r.body.x - r.arena.x, r.body.z - r.arena.z)
		view.letter = 1 - smooth(t / BACK)
		local eye, focus = fightView(r)
		camera(r, eye, focus, 6, dt)
		if t >= BACK then
			beginFight(r, 1)
			t, f = 0, r.fight
		end
	end

	if r.stage == "fight" then
		drive(r, dt)
		if r.time - r.lastTake > 16 then -- давно не попадал: напомним, как победить
			r.lastTake = r.time - 6
			r.tip, r.tipUntil = r.boss.how, r.time + 6
		end
	elseif r.stage == "break" then
		salvo(r, t, 9)
		r.body.speed = 0
		Rules.step(f, r.body, dt)
		if t > 1.9 and not r.shedding then
			r.shedding = true
			shed(r, f.phase)
			Sound.cue("pan", 0.6, 0.5)
			Sound.roar(r.boss.roar, 0.9)
			r.fx.roar(11)
			r.fx.jolt(1.6)
			r.flash = 0.35
			Kit.mood(r.rig, f.phase + 1)
			r.hud.shout(if f.phase == 1 then "БРОНЯ ТРЕСНУЛА!" else "ОН В ЯРОСТИ!", rgb(r.boss.a), 1.8)
		end
		for _, e in f.events do
			if e.kind == "phase" then
				r.shedding = false
				stage(r, "fight")
				Sound.tempo(0.9 + f.phase * 0.12)
				r.tip, r.tipUntil = "Теперь он быстрее. Рывок спасает от любого удара!", r.time + 4
			end
		end
		table.clear(f.events)
	elseif r.stage == "lost" then
		p.jaw = 0.4 + 0.3 * sin(t * 13)
		if r.answer == "again" then
			r.fx.clear()
			beginFight(r, f.phase)
			f = r.fight
		elseif r.answer == "go" then
			ended = true
		end
	end

	if r.stage == "fight" or r.stage == "break" or r.stage == "lost" then
		f = r.fight
		-- босс поворачивается к игроку, голова быстрее тела
		local facing = f.facing
		r.yaw += turnTo(r.yaw, facing + pi) * (1 - math.exp(-2.2 * dt))
		local toCar = math.atan2(r.body.x - r.arena.x, r.body.z - r.arena.z)
		p.look = clamp(turnTo(r.yaw + pi, toCar), -0.8, 0.8)
		if r.time > r.windAt + 0.35 then
			r.windTo, r.jawTo = 0, 0
		end
		p.wind += (r.windTo - p.wind) * (1 - math.exp(-(if r.windTo < 0 then 26 else 5) * dt))
		if r.stage == "break" then
			local roar = clamp((t - 1.8) * 5, 0, 1) * clamp((3.8 - t) * 3, 0, 1)
			p.jaw, p.wind, p.nod = roar, roar, 0.25 * (1 - roar) * smooth(t / 0.4)
			p.tense = 1
		elseif r.stage == "fight" then
			p.jaw += (r.jawTo - p.jaw) * (1 - math.exp(-14 * dt))
			p.nod = -0.25 * r.fx.flinch
			p.tense = (f.phase - 1) * 0.3
		end
		p.speed = 1 + (f.phase - 1) * 0.35
		r.root = C(r.arena.x, 0, r.arena.z) * A(0, r.yaw, 0) * Gifts.hit(Level.id, r.fx.flinch, r.time)
		rage(r, if r.stage == "break" and t > 1.9 then f.phase + 1 else f.phase, dt)
		if r.stage == "lost" then -- смеётся, но не зло
			r.root *= C(0, math.abs(sin(r.time * 7)) * 0.9, 0) * A(-0.06 + 0.06 * sin(r.time * 14), 0, 0)
			p.nod = -0.15 + 0.12 * sin(r.time * 14)
		end
		r.dance = math.max((r.dance or 0) - dt, 0)
		if r.dance > 0 then -- Дэв пляшет под барабан
			r.root *= C(sin(r.time * 9) * 1.2, math.abs(sin(r.time * 9)) * 1.8, 0) * A(0, sin(r.time * 4.5) * 0.5, sin(r.time * 9) * 0.12)
			p.happy = 1
		end
		-- камера
		r.angle += turnTo(r.angle, toCar) * (1 - math.exp(-2.6 * dt))
		if r.stage == "break" and t > 0.2 and t < Rules.BREAK - 0.9 then
			local out = V(sin(r.yaw + pi), 0, cos(r.yaw + pi))
			view.letter = 1
			camera(r, middle + out * 44 + V(0, 22, 0), middle + V(0, 12, 0), 5, dt)
		else
			local eye, focus = fightView(r)
			camera(r, eye, focus, 6, dt)
		end
		view.fight = r.stage ~= "break"
		view.hp, view.phase, view.hearts, view.max = math.max(f.hp, 0), f.phase, f.hearts, r.tries
		view.dash = 1 - clamp(((r.body.dashReadyAt or 0) - os.clock()) / Config.DashCooldown, 0, 1)
		r.hud.tip(if r.time < r.tipUntil then r.tip else "")
		if r.stage == "lost" then
			view.max = 0
		end
	elseif r.stage == "won" then
		view.letter = smooth(t / 0.5) * (1 - smooth((t - WIN + 0.6) / 0.6))
		ended = finale(r, dt)
	end

	-- дрожь ярости мелкая, в спокойном режиме её нет
	local root = r.root
	if p.tense > 0 and not calm() then
		root *= C(sin(r.time * 53) * 0.07 * p.tense, 0, cos(r.time * 47) * 0.07 * p.tense)
	end
	root *= r.extras.update(dt) -- поза ожидания, погода, следы
	-- Слабый телефон: большую модель двигаем через кадр, мелочь и тени босса прячем.
	if Pace.feed(r.pace, dt) ~= r.weak then
		r.weak = not r.weak
		lighten(r, r.weak)
	end
	r.odd = not r.odd
	if not r.weak or r.odd then
		Kit.pose(r.rig, root, p)
	end
	fly(r, dt)
	local body = r.body
	if r.stage ~= "alarm" then
		local joy = r.stage == "won" and t > 5.5
		r.given.place(r.given.player, body.x, body.z, body.yaw, if joy then math.abs(sin(t * 7)) * 1.6 else 0)
		seatEchoes(r, function(i)
			if joy or (r.stage == "break" or r.stage == "won") and t < 1.8 then
				return math.abs(sin(t * 8 + i)) * 1.8
			end
			return 0
		end)
	end
	local safe = f ~= nil and r.stage == "fight" and f.clock < f.safe
	r.shield.CFrame = if safe then C(body.x, 2, body.z) else C(0, -90, 0)
	r.fx.update(dt, if f then f.clock else 0, V(body.x, 2, body.z))
	r.things.update(dt, f, body, r.stage == "fight")
	r.view = view
	r.hud.update(dt, view)
	local quiet = calm()
	r.hud.cover(if dark > 0 then Color3.new(0, 0, 0) else Color3.new(1, 1, 1), if dark > 0 then 1 - dark elseif quiet then 1 else 1 - r.flash)
	local tint = rgb(r.boss.a):Lerp(Color3.new(1, 1, 1), if r.stage == "won" and t > 3.5 then 1 else 0.82)
	r.tone.TintColor = tint
	r.tone.Contrast = if r.stage == "won" and t > 3.5 then 0 else 0.08

	if ended then
		local done = r.given.done
		BossMode.stop()
		done()
	end
end

return BossMode
