-- Гонка у игрока: связь с сервером и машины соперников. Соперники не твёрдые, врезаться можно только в эхо.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level"))
local Cheers = require(Shared:WaitForChild("Cheers"))
local RobotModel = require(Shared:WaitForChild("RobotModel"))
local Theme = require(Shared:WaitForChild("Theme"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local UiRace = require(script.Parent:WaitForChild("UiRace"))

local net = ReplicatedStorage:WaitForChild("RaceNet")
local event = net:WaitForChild("Event") :: RemoteEvent
local motion = net:WaitForChild("Motion") :: UnreliableRemoteEvent

local me = Players.LocalPlayer.UserId
-- Свой робот оранжевый, эхо голубое, финиш зелёный: у соперников другие цвета.
local COLORS = { Color3.fromRGB(255, 215, 60), Color3.fromRGB(160, 90, 255), Color3.fromRGB(240, 240, 250), Color3.fromRGB(255, 130, 200) }

type Rival = { robot: Part, smoke: ParticleEmitter, x: number, z: number, yaw: number, tx: number, tz: number, tyaw: number, done: number, glad: number } -- done, glad: сколько посылок довёз и когда обрадовался
local rivals: { [number]: Rival } = {}

local Race = {
	map = "dock", -- карта этой гонки, выбирают игроки голосами
	active = false, -- игрок сейчас в гонке (отсчёт или заезд)
	onStart = nil :: (() -> ())?,
	onEnd = nil :: (() -> ())?,
}
local view: any = nil
local playing = 0 -- номер гонки, в которой участвует игрок
local results: any = nil
local nextSend = 0

local function clearRivals()
	for _, rival in rivals do
		rival.robot:Destroy()
	end
	rivals = {}
end

local function addRival(id: number, name: string, color: Color3, x: number, z: number, yaw: number): Rival
	local robot = RobotModel.new({ Color = color, Material = Enum.Material.SmoothPlastic }, Theme.Eye, 0)
	robot:SetAttribute("UserId", id) -- по нему PetFollow.client.luau узнаёт, чьи питомцы едут рядом
	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.fromOffset(140, 20)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
	tag.AlwaysOnTop = true
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.GothamBold
	text.TextSize = 15
	text.TextColor3 = color
	text.TextStrokeTransparency = 0.3
	local owner = Players:GetPlayerByUserId(id)
	local sign = if owner then owner:GetAttribute("Sign") or "" else ""
	text.Text = if sign ~= "" then `{sign} {name}` else name -- знак за собранную коллекцию
	text.Parent = tag
	tag.Parent = robot
	robot.Parent = workspace
	return { robot = robot, smoke = Effects.smoke(robot), x = x, z = z, yaw = yaw, tx = x, tz = z, tyaw = yaw, done = 0, glad = -9 }
end

local function myPlace(list: { any }): any
	for _, racer in list do
		if racer.id == me then
			return racer
		end
	end
	return nil
end

event.OnClientEvent:Connect(function(new)
	if not script.Parent then
		return -- скрипты запущены заново (выход из «Облавы»), это старая копия
	end
	view = new
	local mine = myPlace(new.racers)
	if new.phase == "countdown" and mine and playing ~= new.round then
		playing = new.round
		results = nil
		clearRivals()
		Race.map = new.map
		Race.active = true
		if Race.onStart then
			Race.onStart()
		end
	elseif playing == new.round and playing > 0 and new.phase == "idle" and results == nil then
		results = new.results
		playing = 0 -- итог показываем один раз: сервер шлёт его снова, когда кто-то встаёт в очередь
		clearRivals()
		if Race.active then
			Race.active = false
			if Race.onEnd then
				Race.onEnd()
			end
		end
	end
end)

motion.OnClientEvent:Connect(function(list)
	if not script.Parent or not view or not Race.active or not myPlace(view.racers) then
		return
	end
	for _, spot in list do
		local id, x, z, yaw, crashes = spot[1], spot[2], spot[3], spot[4], spot[5]
		if id ~= me then
			local rival = rivals[id]
			if not rival then
				-- Цвет зависит от места в списке по id, чтобы у всех был одинаковым.
				local name, order = "", 1
				for _, racer in view.racers do
					if racer.id == id then
						name = racer.name
					elseif racer.id < id then
						order += 1
					end
				end
				rival = addRival(id, name, COLORS[(order - 1) % #COLORS + 1], x, z, yaw)
				rivals[id] = rival
			end
			rival.tx, rival.tz, rival.tyaw = x, z, yaw
			rival.smoke.Enabled = crashes > 0
			rival.robot:SetAttribute("Crashes", crashes) -- вмятины видны всем
		end
	end
end)

local function queued(): boolean
	return view ~= nil and myPlace(view.queue) ~= nil
end

-- map: карта, на которой игрок сейчас. nil: всё равно какая.
function Race.join(map: string?)
	event:FireServer("join", map)
end

function Race.delivered(index: number)
	if Race.active then
		event:FireServer("deliver", index)
	end
end

-- Батарея села или игрок сдался.
function Race.quit()
	if Race.active then
		event:FireServer("leave")
	end
end

-- Батарея села, а гонка ещё идёт: не ждём, едем дальше один. Монеты за довезённое сервер даст в конце.
function Race.exit()
	Race.quit()
	Race.active, playing, results = false, 0, nil
	clearRivals()
end

-- Ушёл в меню: из гонки и из очереди на неё.
function Race.leave()
	if queued() then
		event:FireServer("leave")
	end
	Race.exit()
end

-- Сколько секунд до общего старта. 0, если уже можно ехать.
function Race.wait(): number
	if not Race.active or not view then
		return 0
	end
	return math.max(view.startAt - workspace:GetServerTimeNow(), 0)
end

UiRace.button:Connect(function()
	if queued() then
		event:FireServer("leave")
	elseif not Race.active then
		results = nil
		Race.join(Level.id)
	end
end)

function Race.update(dt: number, x: number, z: number, yaw: number, crashes: number, state: string)
	local now = workspace:GetServerTimeNow()
	if Race.active and state ~= "over" and now >= nextSend then
		nextSend = now + Config.RaceSend
		motion:FireServer(x, z, yaw, crashes)
	end
	if not Race.active and state ~= "over" then
		results = nil -- игрок уже поехал один, таблица мешает
	end
	local k = 1 - math.exp(-14 * dt)
	for id, rival in rivals do
		local racer = nil
		for _, r in view.racers do
			racer = if r.id == id then r else racer
		end
		if not racer or racer.out then
			rival.robot:Destroy()
			rivals[id] = nil
			continue
		end
		-- Новая поездка начинается в другом месте: туда сразу, без проезда через всю карту.
		if math.abs(rival.tx - rival.x) + math.abs(rival.tz - rival.z) > 20 then
			rival.x, rival.z, rival.yaw = rival.tx, rival.tz, rival.tyaw
		else
			local turn = (rival.tyaw - rival.yaw + math.pi) % (2 * math.pi) - math.pi
			rival.x += (rival.tx - rival.x) * k
			rival.z += (rival.tz - rival.z) * k
			rival.yaw += turn * k
		end
		-- Соперник довёз посылку: видно его танец.
		if racer.done > rival.done then
			rival.done, rival.glad = racer.done, now
		end
		local up, pitch, roll = 0, 0, 0
		if now - rival.glad < Config.CheerTime then
			local owner = Players:GetPlayerByUserId(id)
			up, pitch, roll = Cheers.pose(Cheers.of(owner and owner:GetAttribute("Skin") or ""), now - rival.glad)
		end
		rival.robot.CFrame = CFrame.new(rival.x, 1.5 + up + Level.lift(rival.x, rival.z), rival.z) * CFrame.Angles(0, rival.yaw, 0) * CFrame.Angles(pitch, 0, roll)
	end
	UiRace.update({
		me = me,
		active = Race.active,
		queued = queued(),
		phase = if view then view.phase else "idle",
		map = Race.map,
		waiting = if view then #view.queue else 0,
		racers = if view then view.racers else {},
		results = results,
		wait = if view then view.startAt - now else 0,
		left = if view then view.endsAt - now else 0,
		state = state,
	})
end

return Race
