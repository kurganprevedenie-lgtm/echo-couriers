-- Сервер гонки: собирает игроков, даёт общий старт, проверяет доставки и раздаёт места.
-- Ведёт машину каждый у себя, сюда приходит только её положение, чтобы показать соперникам.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Level = require(Shared:WaitForChild("Level"))
local Rules = require(Shared:WaitForChild("RaceRules"))
local Rewards = require(script.Parent:WaitForChild("Rewards"))

local net = Instance.new("Folder")
net.Name = "RaceNet"
local event = Instance.new("RemoteEvent")
event.Name = "Event"
event.Parent = net
local motion = Instance.new("UnreliableRemoteEvent")
motion.Name = "Motion"
motion.Parent = net
net.Parent = ReplicatedStorage

local state = Rules.new()
local spots: { [number]: { any } } = {} -- последнее положение каждой машины
local joinedAt: { [Player]: number } = {}

local function snapshot()
	return {
		phase = state.phase,
		round = state.round,
		map = state.map,
		queue = state.queue,
		racers = Rules.standings(state.racers),
		results = state.results,
		startAt = state.startAt,
		endsAt = state.endsAt,
	}
end

local function announce()
	event:FireAllClients(snapshot())
end

event.OnServerEvent:Connect(function(player, action, index)
	local now = workspace:GetServerTimeNow()
	if action == "join" then
		-- Не чаще двух раз в секунду, чтобы кнопкой нельзя было завалить сервер.
		if now - (joinedAt[player] or 0) < 0.5 then
			return
		end
		joinedAt[player] = now
		Rules.join(state, player.UserId, player.DisplayName, index) -- index здесь карта, где нажали кнопку
		announce()
	elseif action == "leave" then
		local before = #state.queue
		local wasRacing = spots[player.UserId] ~= nil
		Rules.leave(state, player.UserId)
		spots[player.UserId] = nil
		if #state.queue ~= before or wasRacing then
			announce()
		end
	elseif action == "deliver" and type(index) == "number" then
		if Rules.deliver(state, player.UserId, index, now) then
			announce()
		end
	end
end)

local function isRacer(id: number): boolean
	for _, racer in state.racers do
		if racer.id == id then
			return not racer.out
		end
	end
	return false
end

local function within(value: any, limit: number): boolean
	return type(value) == "number" and value == value and math.abs(value) <= limit
end

motion.OnServerEvent:Connect(function(player, x, z, yaw, crashes)
	if not isRacer(player.UserId) then
		return
	end
	local edge = Level.sizeOf(state.map) / 2 + 30 -- в «Москве» дороги начинаются за краем карты
	if within(x, edge) and within(z, edge) and within(yaw, 1e6) and within(crashes, Config.MaxCrashes) then
		spots[player.UserId] = { player.UserId, x, z, yaw, crashes }
	end
end)

Players.PlayerAdded:Connect(function(player)
	event:FireClient(player, snapshot())
end)
for _, player in Players:GetPlayers() do
	event:FireClient(player, snapshot())
end
Players.PlayerRemoving:Connect(function(player)
	Rules.leave(state, player.UserId)
	spots[player.UserId] = nil
	joinedAt[player] = nil
	announce()
end)

local nextSend = 0
local paid = 0 -- за какую гонку монеты уже выданы
RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	if Rules.tick(state, now, #Players:GetPlayers()) then
		if state.phase ~= "running" then
			spots = {}
		end
		-- Гонка только что кончилась: монеты за места.
		if state.phase == "idle" and state.round > paid then
			paid = state.round
			for place, racer in state.results do
				local player = Players:GetPlayerByUserId(racer.id)
				if player and Rewards.race and racer.coins and racer.coins > 0 then
					Rewards.race(player, racer.coins, place)
				end
			end
		end
		announce()
	end
	if #state.racers == 0 or now < nextSend then
		return
	end
	nextSend = now + Config.RaceSend
	local list = {}
	for _, spot in spots do
		table.insert(list, spot)
	end
	for _, racer in state.racers do
		local player = Players:GetPlayerByUserId(racer.id)
		if player then
			motion:FireClient(player, list)
		end
	end
end)
