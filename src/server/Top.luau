-- Таблицы лучших игроков, общие для всех серверов (OrderedDataStore). Правила в src/shared/Score.luau.
-- Числа берём только из сохранения, которое ведёт Pets.server.luau. Из Studio в таблицы не пишем.
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local UserService = game:GetService("UserService") :: any
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Score = require(Shared:WaitForChild("Score"))

local FRESH = 90 -- секунд показываем прочитанное: у Roblox предел на чтение таблиц
local AGAIN = 15 -- не прочиталось: через столько секунд пробуем снова
local STUDIO = RunService:IsStudio()

type Cache = { at: number, rows: { Score.Row }, ok: boolean, loading: boolean }
local caches: { [string]: Cache } = {}
local names: { [number]: string } = {}
local posted: { [number]: { [string]: number } } = {} -- что уже записано за этот вход

local Top = {}

local function open(name: string): any
	return DataStoreService:GetOrderedDataStore(name)
end

-- Имена сразу для всей таблицы, одной просьбой.
local function findNames(rows: { Score.Row })
	local unknown = {}
	for _, row in rows do
		if not names[row.id] then
			table.insert(unknown, row.id)
		end
	end
	if #unknown > 0 then
		pcall(function()
			for _, info in UserService:GetUserInfosByUserIdsAsync(unknown) do
				names[info.Id] = info.DisplayName
			end
		end)
	end
	for _, row in rows do
		row.name = names[row.id] or ""
	end
end

local function read(board: string, map: string?): Cache
	local name = Score.store(board, map)
	local cache = caches[name]
	if not cache then
		cache = { at = -math.huge, rows = {}, ok = false, loading = false }
		caches[name] = cache
	end
	if cache.loading then -- другой игрок уже попросил: ждём вместе
		local stop = os.clock() + 10
		while cache.loading and os.clock() < stop do
			task.wait(0.1)
		end
	elseif os.clock() >= cache.at then
		cache.loading = true
		local rows: { Score.Row } = {}
		local ok = pcall(function()
			for _, entry in open(name):GetSortedAsync(Score.rising(board), Score.SIZE):GetCurrentPage() do
				local id = tonumber(entry.key)
				if id then
					table.insert(rows, { id = id, name = "", value = entry.value })
				end
			end
		end)
		if ok then
			findNames(rows)
			cache.rows = rows
		end
		cache.ok = ok or cache.ok
		cache.at = os.clock() + (if ok then FRESH else AGAIN)
		cache.loading = false
	end
	return cache
end

-- Таблица для игрока. live: { { player, profile } }, кто сейчас на сервере.
function Top.get(player: Player, board: string, map: string?, live: { any }): any
	local cache = read(board, map)
	local here = {}
	for _, one in live do
		local value = Score.value(one.profile, board, map)
		if value then
			table.insert(here, { id = one.player.UserId, name = one.player.DisplayName, value = value })
		end
	end
	local rows = Score.merge(board, cache.rows, here)
	local mine = nil
	for place, row in rows do
		if row.id == player.UserId then
			mine = { place = if place <= Score.SIZE then place else nil, value = row.value }
		end
	end
	return { rows = table.move(rows, 1, math.min(#rows, Score.SIZE), 1, {}), mine = mine, ok = cache.ok or STUDIO }
end

-- Записать в таблицы то, что изменилось. Не записалось: попробует следующее сохранение.
function Top.post(player: Player, profile: any)
	if STUDIO then
		return
	end
	local id = player.UserId
	local done = posted[id] or {}
	posted[id] = done
	local function put(board: string, map: string?)
		local value, name = Score.value(profile, board, map), Score.store(board, map)
		if value and done[name] ~= value then
			local ok = pcall(function()
				open(name):SetAsync(tostring(id), value)
			end)
			if ok then
				done[name] = value
			end
		end
	end
	for _, board in Score.boards do
		if board ~= "time" then
			put(board)
		end
	end
	for _, map in Level.ids do
		put("time", map)
	end
end

function Top.forget(player: Player)
	posted[player.UserId] = nil
end

return Top
