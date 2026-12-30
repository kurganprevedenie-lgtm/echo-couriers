-- Питомцы: сохранение игрока, сундуки, монеты, спины и покупки. Всё решает сервер, игра игрока только показывает.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Collections = require(Shared:WaitForChild("Collections"))
local Level = require(Shared:WaitForChild("Level"))
local PetRules = require(Shared:WaitForChild("PetRules"))
local Friends = require(Shared:WaitForChild("Friends"))
local Pets = require(Shared:WaitForChild("Pets"))
local Season = require(Shared:WaitForChild("Season"))
local Shop = require(Shared:WaitForChild("Shop"))
local Stars = require(Shared:WaitForChild("Stars"))
local Quests = require(Shared:WaitForChild("Quests"))
local Twist = require(Shared:WaitForChild("Twist"))
local Tape = require(Shared:WaitForChild("Tape"))
local Garage = require(Shared:WaitForChild("Garage"))
local Postcards = require(Shared:WaitForChild("Postcards"))
local BigParcel = require(Shared:WaitForChild("BigParcel"))
local Score = require(Shared:WaitForChild("Score"))
local Purchases = require(script.Parent:WaitForChild("Purchases"))
local Rewards = require(script.Parent:WaitForChild("Rewards"))
local Stats = require(script.Parent:WaitForChild("Stats"))
local Top = require(script.Parent:WaitForChild("Top"))

-- Промокоды: сколько бесплатных спинов дают. Каждый игрок вводит код один раз. Добавляй новые для роликов и обновлений.
local CODES = { ["СТАРТ"] = 2, ["ЭХО"] = 2, ["START"] = 2 }

local STUDIO = RunService:IsStudio()
local LOCK = 150 -- секунд: дольше этого чужой сервер запись не держит
local SAVE_EVERY = 60

type Session = {
	profile: PetRules.Profile, saves: boolean, paid: boolean, passes: { [string]: boolean },
	freeAt: number, tripAt: number, routes: { [number]: boolean }, map: string, time: number, crashes: number, honest: boolean, earned: number, race: boolean, twist: number?, calls: number, callsAt: number, busy: boolean, closed: boolean, since: number, trips: number,
	liked: { [number]: boolean }, -- кому уже поставил сердечко
	fresh: { map: string, time: number }?, tapes: { [string]: buffer }, -- только что засчитанная смена и записи лучших смен для друзей
}
local sessions: { [Player]: Session } = {}
local joining: { [Player]: { any } } = {} -- сохранение ещё грузится. Внутри доставки, которые игрок уже успел сделать
local closing: { [number]: boolean } = {} -- прошлый вход этого игрока ещё сохраняется

local net = Instance.new("Folder")
net.Name = "PetsNet"
local ask = Instance.new("RemoteFunction")
ask.Name = "Ask"
ask.Parent = net
local push = Instance.new("RemoteEvent")
push.Name = "Push"
push.Parent = net

local store: DataStore? = nil
do
	local ok, result = pcall(DataStoreService.GetDataStore, DataStoreService, "Pets_v1")
	store = if ok then result else nil
end
local SERVER = if game.JobId ~= "" then game.JobId else HttpService:GenerateGUID(false)

local function keyOf(player: Player): string
	return "p" .. player.UserId
end

-- Загружает запись и помечает, что она открыта на этом сервере. nil: пока занята или сбой.
local function load(player: Player): (PetRules.Profile?, boolean)
	if not store then
		return nil, false
	end
	local busy, found = false, nil
	local ok = pcall(function()
		store:UpdateAsync(keyOf(player), function(saved)
			busy = false
			saved = saved or {}
			local lock = saved.lock
			if lock and lock.server ~= SERVER and os.time() - lock.at < LOCK then
				busy = true -- игрок ещё не сохранился на прошлом сервере
				return nil
			end
			found = saved.data
			saved.lock = { server = SERVER, at = os.time() }
			return saved
		end)
	end)
	if ok and not busy then
		return PetRules.repair(found), false
	end
	return nil, busy
end

-- Сохраняет. leave: запись больше не занята. true, только если записалось.
local function save(player: Player, session: Session, leave: boolean): boolean
	if not session.saves or not store then
		return STUDIO -- в Studio без сохранения всё равно можно проверять покупки
	end
	local mine = false
	local ok = pcall(function()
		store:UpdateAsync(keyOf(player), function(saved)
			if session.closed and not leave then
				return nil -- уже вышел: последнее слово за прощальным сохранением
			end
			mine = not saved or not saved.lock or saved.lock.server == SERVER
			if not mine then
				return nil -- запись уже забрал другой сервер, чужое не затираем
			end
			return { data = session.profile, lock = if leave then nil else { server = SERVER, at = os.time() } }
		end)
	end)
	return ok and mine
end

local function vip(session: Session): boolean
	return session.passes.vip == true
end

local function slots(session: Session): number
	return if session.passes.second then 2 else 1
end

-- Что видит игрок. Лишнего вроде списка покупок не отправляем.
local function view(session: Session)
	local p = session.profile
	return {
		coins = p.coins, free = p.free, keys = p.keys, pets = p.pets, worn = p.worn, trails = p.trails, trail = p.trail,
		pity = p.pity, bought = p.bought, streak = p.streak, today = p.today, paid = session.paid, passes = session.passes,
		trips = p.trips, maps = p.maps, friends = p.friends, calm = p.calm, quests = p.quests, twist = p.twist, cards = p.cards, stats = p.stats, skins = p.skins, skin = p.skin, season = p.season, signs = p.signs, opened = p.opened, slots = slots(session), saves = session.saves or STUDIO, stored = session.saves, nextFree = math.max(session.freeAt - os.clock(), 0),
	}
end

local function today(): number
	return os.time() // 86400
end

local function announce(player: Player, session: Session, extra: any?)
	local count = 0
	for _ in session.profile.pets do
		count += 1
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats :: any)["🐾"].Value = count;
		(stats :: any)["⭐"].Value = Stars.total(session.profile.maps);
		(stats :: any)["🏅"].Value = Collections.badges(session.profile.trails, session.profile.signs)
	end
	-- Надетых питомцев и след видят все игроки.
	player:SetAttribute("Pets", table.concat(session.profile.worn, ","))
	player:SetAttribute("Trail", session.profile.trail)
	player:SetAttribute("Skin", session.profile.skin)
	player:SetAttribute("Calm", session.profile.calm)
	player:SetAttribute("Lang", if session.profile.lang ~= "" then session.profile.lang else nil)
	player:SetAttribute("TwistTime", if session.profile.twist.day == today() then session.profile.twist.time else 0) -- рекорд «Смены дня» видят друзья
	player:SetAttribute("Sign", Collections.badges(session.profile.trails, session.profile.signs))
	if session.saves then
		Stats.progress(player, session.profile)
	end
	push:FireClient(player, view(session), extra)
end

local function ownsPass(player: Player, item: Shop.Item): boolean
	if item.id == 0 then
		return false
	end
	local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, item.id)
	return ok and owns
end

-- Вышел, пока игра загружалась: отпускаем запись, иначе следующий вход ждал бы до двух минут.
local function free(player: Player, profile: PetRules.Profile?)
	if profile and store then
		pcall(store.UpdateAsync, store, keyOf(player), function(saved)
			if not saved or not saved.lock or saved.lock.server ~= SERVER then
				return nil
			end
			saved.lock = nil
			return saved
		end)
	end
end

local actions: { [string]: (Player, Session, any, any, any, any) -> any } = {}

local function join(player: Player)
	if sessions[player] or joining[player] then
		return
	end
	joining[player] = {}
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local pets = Instance.new("IntValue")
	pets.Name = "🐾" -- значки вместо слов: их понимают на любом языке
	pets.Parent = stats
	local stars = Instance.new("IntValue")
	stars.Name = "⭐"
	stars.Parent = stats
	local sign = Instance.new("StringValue") -- знаки за коллекции видят все в списке игроков
	sign.Name = "🏅"
	sign.Parent = stats
	stats.Parent = player

	local profile = nil
	-- Вышел и сразу вернулся на этот же сервер: сначала пусть запишется прошлый раз.
	while closing[player.UserId] and player.Parent do
		task.wait(0.2)
	end
	-- Запись ещё держит прошлый сервер: ждём, пока отпустит (не дольше LOCK). При сбое пробуем шесть раз.
	local fails, started = 0, os.clock()
	while player.Parent do
		local busy
		profile, busy = load(player)
		fails += if busy then 0 else 1
		if profile or STUDIO or fails >= 6 or os.clock() - started > LOCK + 30 then
			break
		end
		task.wait(if busy then 6 else fails * 2)
	end
	if not player.Parent then
		free(player, profile)
		return
	end
	-- Где нельзя узнать правила страны, считаем, что платные сундуки запрещены.
	local paid = STUDIO
	if not STUDIO then
		local ok, info = pcall(PolicyService.GetPolicyInfoForPlayerAsync, PolicyService, player)
		paid = ok and not (info :: any).ArePaidRandomItemsRestricted
	end
	local passes = {}
	for _, item in Shop.items do
		if item.kind == "pass" then
			passes[item.key] = ownsPass(player, item) or nil
		end
	end
	if not player.Parent then
		free(player, profile)
		return
	end
	local session: Session = {
		profile = profile or PetRules.new(), saves = profile ~= nil, paid = paid, passes = passes,
		freeAt = os.clock() + PetRules.FREE_TIME, tripAt = 0, routes = {}, map = "", time = 0, crashes = 0, honest = false, earned = 0, race = false, calls = 0, callsAt = 0, busy = false, closed = false, since = os.clock(), trips = 0,
		fresh = nil, tapes = {}, liked = {},
	}
	sessions[player] = session
	Quests.roll(session.profile.quests, today())
	Twist.roll(session.profile.twist, today())
	local gift = PetRules.daily(session.profile, today(), vip(session))
	announce(player, session, { gift = gift, streak = session.profile.streak, sets = Collections.collect(session.profile.pets, session.profile.trails) })
	-- Доставки, сделанные во время загрузки, не пропадают: засчитываем с настоящим временем.
	local early = joining[player] or {}
	joining[player] = nil
	for _, trip in early do
		actions.trip(player, session, trip.map, trip.route, trip.report, trip.at)
	end
end

local leaving = 0 -- сколько прощальных сохранений ещё идёт
local function leave(player: Player)
	local session = sessions[player]
	joining[player] = nil
	if session then
		leaving += 1
		closing[player.UserId] = true
		sessions[player] = nil
		session.closed = true
		-- На какой карте ушёл и сколько минут играл.
		Stats.event(player, "Leave", if session.map ~= "" then session.map else "menu", math.floor((os.clock() - session.since) / 60))
		Stats.event(player, "LeaveTrips", `{math.min(session.trips, 20)}`)
		for try = 1, 3 do
			if not session.saves or save(player, session, true) then
				break
			end
			task.wait(try)
		end
		closing[player.UserId] = nil
		if session.saves then
			Top.post(player, session.profile)
		end
		if not sessions[player] then
			Top.forget(player)
		end
		leaving -= 1
	end
end

local random = Random.new()
local sharedTrip: () -> () -- определена ниже: общая посылка сервера

function actions.get(_, session)
	return view(session)
end

function actions.open(player, session, chest, pay)
	if type(chest) ~= "string" or type(pay) ~= "string" then
		return { error = "Не получилось" }
	end
	local result, why = PetRules.open(session.profile, chest, pay, random:NextNumber(), session.paid)
	if not result then
		return { error = why }
	end
	Stats.event(player, "Chest", `{chest} {pay}`)
	if pay == "coins" then
		Stats.coins(player, -(Pets.chestById[chest].coins or 0), session.profile.coins, "chest")
	end
	-- Ключи куплены за Robux: такое открытие сохраняем сразу.
	if pay == "keys" then
		task.spawn(save, player, session, false)
	end
	local quest = PetRules.quest(session.profile, { { "chest", 1 } })
	announce(player, session, {
		quest = quest,
		steps = PetRules.season(session.profile, if quest then #quest.texts * Season.XP.quest else 0),
		sets = Collections.collect(session.profile.pets, session.profile.trails),
	})
	return result
end

function actions.wear(player, session, id)
	if type(id) == "string" and PetRules.wear(session.profile, id, slots(session)) then
		announce(player, session)
	end
	return nil
end

function actions.skin(player, session, id)
	if type(id) ~= "string" then
		return nil
	end
	local before, had = session.profile.coins, session.profile.skins[id]
	local why = PetRules.useSkin(session.profile, id)
	if not why then
		if not had then
			Stats.event(player, "Skin", id)
			Stats.coins(player, session.profile.coins - before, session.profile.coins, "skin")
		end
		announce(player, session)
	end
	return { error = why }
end

-- Тряска камеры и вспышки: можно выключить в «Как играть».
function actions.calm(player, session, on)
	session.profile.calm = on == true
	announce(player, session)
	return nil
end

-- Язык надписей из меню.
function actions.lang(player, session, chosen)
	if chosen == "ru" or chosen == "en" then
		session.profile.lang = chosen
		announce(player, session)
	end
	return nil
end

-- Таблица лучших игроков из меню.
function actions.top(player, _, board, map)
	if not Score.known(board, map) then
		return nil
	end
	local live = {}
	for owner, session in sessions do
		if session.saves or STUDIO then
			table.insert(live, { player = owner, profile = session.profile })
		end
	end
	return Top.get(player, board, map, live)
end

-- Нашёл спрятанную открытку. Награда маленькая и один раз за каждую.
function actions.card(player, session, map, index)
	local found = Postcards.find(session.profile.cards, map, index)
	if found then
		session.profile.coins += found.coins
		PetRules.addFree(session.profile, found.spins)
		Stats.event(player, "Card", `{found.map} {found.index}`)
		announce(player, session, { card = found })
	end
	return nil
end

-- Запись засчитанной смены: её увидят друзья, пока игрок на сервере. В сохранение не пишем, наград за неё нет.
function actions.tape(player, session, map, data)
	local fresh = session.fresh
	session.fresh = nil -- одна запись на смену, вторую не разбираем
	if not fresh or fresh.map ~= map then
		return nil
	end
	local before = player:GetAttribute("Tape_" .. map)
	local trips = if not before or fresh.time < before then Tape.read(map, data) else nil
	if trips then
		local sum = 0
		for _, trip in trips do
			sum += Tape.length(trip)
		end
		if sum <= fresh.time + 1 then
			session.tapes[map] = data
			player:SetAttribute("Tape_" .. map, fresh.time)
		end
	end
	return nil
end

-- Гараж другого игрока: только то, что не стыдно показать всем (Garage.card).
local function byId(id: any): (Player?, Session?)
	for owner, session in sessions do
		if owner.UserId == id then
			return owner, session
		end
	end
	return nil, nil
end

function actions.garage(_, _, id)
	local _, session = byId(id)
	return if session then Garage.card(session.profile) else nil
end

-- Сердечко за гараж: одному игроку один раз за вход. Наград нет, слов писать нельзя.
function actions.like(player, session, id)
	local owner, theirs = byId(id)
	if owner and theirs and owner ~= player and not session.liked[id] then
		session.liked[id] = true
		announce(owner, theirs, { like = player.DisplayName })
	end
	return nil
end

function actions.tapeOf(_, _, id, map)
	local _, session = byId(id)
	return if session and type(map) == "string" then session.tapes[map] else nil
end

function actions.trail(player, session, id)
	if type(id) == "string" and PetRules.useTrail(session.profile, id) then
		announce(player, session)
	end
	return nil
end

-- Доставка. Езду считает игра игрока, поэтому сервер следит за временем между доставками, порядком и дневным пределом.
-- report: { tricks, count, time, crashes }, рассказ игры игрока. Монеты за трюки ограничены, время и аварии проверяет Stars.honest.
-- at: когда посылку довезли, если сохранение тогда ещё грузилось. Игра игрока это число прислать не может.
function actions.trip(player, session, map, route, report, at)
	local now = at or os.clock()
	if type(map) ~= "string" or type(route) ~= "number" or not table.find(Level.ids, map) or route % 1 ~= 0 or route < 1 or route > #Level.routesOf(map) then
		return nil
	elseif now - session.tripAt < math.max(PetRules.TRIP_TIME, Stars.gap(map, route, 2)) then
		return nil -- так быстро не ездит никто, даже в «Смене дня»
	end
	local wall = if route > 1 then now - session.tripAt else nil
	session.tripAt = now
	if route == 1 or map ~= session.map then
		session.routes, session.map = {}, map
		session.time, session.crashes, session.honest, session.earned, session.race = 0, 0, route == 1, 0, false
		-- «Смена дня»: номер дня, если карта правда сегодняшняя. Минута после полуночи: ещё вчерашняя.
		session.twist = nil
		if type(report) == "table" and report.twist == true then
			for _, day in { today(), (os.time() - 60) // 86400 } do
				if Twist.pick(day, Level.ids) == map then
					session.twist = day
					break
				end
			end
		end
	end
	-- Обычную смену и «Смену дня» не смешиваем.
	if (type(report) == "table" and report.twist == true) ~= (session.twist ~= nil) then
		session.honest = false
	end
	local faster = if session.twist then Twist.speed(select(2, Twist.pick(session.twist, Level.ids)).id) else nil
	if session.routes[route] then
		return nil
	end
	session.routes[route] = true
	session.profile.trips += 1
	session.trips += 1
	Friends.meet(session.profile.friends, map, route)
	local met = session.profile.friends[Level.routesOf(map)[route].id]
	if Friends.grew(met) and Friends.level(met) == #Friends.STEPS then
		session.profile.coins += Friends.COINS -- подарок лучшего друга
	end
	local happened: { any } = { { "trip", 1, map } }
	if Stars.honest(map, route, report, wall, faster) then
		if report.crashes == 0 then
			table.insert(happened, { "clean", 1 })
		end
		if route > 1 then
			-- Не больше двух трюков на каждое эхо.
			local count = math.min(math.ceil(PetRules.trickCoins(route, report.count)), (route - 1) * 2)
			session.profile.stats.tricks += count
			table.insert(happened, { "trick", count })
		end
		session.profile.stats.crashes += report.crashes
		session.time += report.time
		session.crashes += report.crashes
	else
		session.honest = false -- смена без звёзд, монеты за доставку остаются
	end
	-- В гонке времени в отчёте нет: там звёзд не бывает.
	session.race = session.race or type(report) ~= "table" or report.time == nil
	local base = PetRules.COINS_TRIP + PetRules.trickCoins(route, if type(report) == "table" then report.tricks else nil)
	local shift, xp = nil, Season.XP.trip
	local last = #Level.routesOf(map) -- у больших карт поездок больше восьми
	if route == last then
		local all = true
		for i = 1, last do
			all = all and session.routes[i] == true
		end
		base += if all then PetRules.COINS_SHIFT else 0
		if all then
			table.insert(happened, { "shift", 1 })
			session.profile.stats.shifts += 1
			xp += Season.XP.shift
		end
		if all and session.honest then
			if session.twist then
				-- Правило меняет езду, поэтому звёзды и рекорд карты не трогаем: у смены дня свои.
				local result = PetRules.twist(session.profile, session.twist, session.time, Stars.limit(map))
				shift = { map = map, stars = Stars.count(map, session.time, session.crashes), time = math.floor(session.time * 10 + 0.5) / 10, crashes = session.crashes,
					record = result.record, before = result.before, fresh = 0, coins = 0, twist = result }
			else
				shift = Stars.finish(session.profile.maps, map, session.time, session.crashes)
				session.fresh = { map = map, time = shift.time }
			end
			table.insert(happened, { "stars", shift.stars })
		elseif all and not session.race and not session.twist then
			-- Всё довёз, но время не сошлось (связь пропадала): звезда за посылки, без рекорда. Пустого экрана быть не должно.
			shift = Stars.finish(session.profile.maps, map, Stars.limit(map) + 1, session.crashes) :: any
			shift.unsure = true
			table.insert(happened, { "stars", shift.stars })
		end
		if shift then
			session.profile.coins += shift.coins -- за новую звезду, один раз и сверх дневного предела
		end
	end
	local got = PetRules.earn(session.profile, base, vip(session))
	session.earned += got
	if shift then
		shift.earned = session.earned -- монеты за всю смену: их видно под звёздами
	end
	Stats.coins(player, got, session.profile.coins, "trip")
	if shift then
		Stats.event(player, if session.twist then "TwistStars" else "ShiftStars", `{map} {shift.stars}`, shift.time)
	end
	local quest = PetRules.quest(session.profile, happened)
	xp += if quest then #quest.texts * Season.XP.quest else 0
	announce(player, session, { coins = got, shift = shift, quest = quest, steps = PetRules.season(session.profile, xp) })
	sharedTrip()
	return got
end

-- «Общая посылка»: каждая доставка на сервере приближает праздник для всех.
local big = BigParcel.new(1)
sharedTrip = function()
	local count = 0
	for _ in sessions do
		count += 1
	end
	local tell, party = BigParcel.add(big, count)
	if not tell then
		return
	end
	for player, session in sessions do
		local extra = { big = { count = big.count, goal = big.goal, party = party, coins = 0 } }
		if party then
			extra.big.coins = PetRules.earn(session.profile, BigParcel.COINS, false) -- в пределах дневного потолка
		end
		announce(player, session, extra)
	end
	if party then
		BigParcel.next(big, count)
	end
end

function actions.code(player, session, text)
	if type(text) ~= "string" or #text > 60 then
		return { error = "Нет такого кода" }
	end
	-- Большие и маленькие буквы не различаем: string.upper не знает русских.
	local code = ""
	for _, c in utf8.codes(if utf8.len(text) then text else "") do
		if c >= 0x430 and c <= 0x44F then
			c -= 0x20
		end
		code ..= if c == 32 then "" else utf8.char(c):upper()
	end
	local gift = CODES[code]
	if not gift then
		return { error = "Нет такого кода" }
	elseif session.profile.codes[code] then
		return { error = "Этот код уже введён" }
	end
	session.profile.codes[code] = true
	PetRules.addFree(session.profile, gift)
	announce(player, session)
	return { ok = `+{gift} бесплатных спина` }
end

local function give(player: Player, session: Session, item: Shop.Item, receipt: string)
	PetRules.grant(session.profile, item, receipt)
	Stats.event(player, "Purchase", item.key, item.price)
	announce(player, session, { bought = item.key })
end

-- Пробная покупка: только в Studio и только пока у товара нет номера.
function actions.test(player, session, key)
	local item = type(key) == "string" and Shop.byKey[key]
	if not STUDIO or not item or item.id ~= 0 or (item.once and session.profile.bought[item.key]) then
		return nil
	end
	if item.kind == "pass" then
		session.passes[item.key] = true
	end
	give(player, session, item, HttpService:GenerateGUID(false))
	return true
end

-- Монеты за место в гонке: с питомцами и VIP, в пределах дневного потолка.
Rewards.race = function(player, coins, place)
	local session = sessions[player]
	if session then
		session.profile.stats.races += 1
		session.profile.stats.wins += if place == 1 then 1 else 0
		local got = PetRules.earn(session.profile, coins, vip(session))
		Stats.coins(player, got, session.profile.coins, "race")
		announce(player, session, { coins = got })
	end
end

ask.OnServerInvoke = function(player, action, a, b, c)
	local session = sessions[player]
	local run = type(action) == "string" and actions[action]
	local early = joining[player]
	if not session and early and action == "trip" and #early < 12 then
		table.insert(early, { map = a, route = b, report = c, at = os.clock() })
	end
	if not session or not run then
		return nil
	end
	-- Не больше 12 просьб в секунду.
	local now = os.clock()
	if now - session.callsAt > 1 then
		session.calls, session.callsAt = 0, now
	end
	session.calls += 1
	if session.calls > 12 then
		return { error = "Подожди секунду" }
	end
	return run(player, session, a, b, c)
end
net.Parent = ReplicatedStorage

for _, item in Shop.items do
	if item.kind == "product" then
		Purchases.on(item.id, function(player, receipt)
			local session = sessions[player]
			-- Без сохранения не выдаём: иначе купленное пропало бы при выходе.
			if not session or not session.saves or session.closed then
				return false
			end
			give(player, session, item, receipt.PurchaseId)
			return save(player, session, false)
		end)
	end
end
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, bought)
	local session = sessions[player]
	if not bought or not session then
		return
	end
	for _, item in Shop.items do
		if item.kind == "pass" and item.id == id and id ~= 0 then
			session.passes[item.key] = true
			announce(player, session, { bought = item.key })
		end
	end
end)

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(leave)
for _, player in Players:GetPlayers() do
	task.spawn(join, player)
end

-- Спин за время в игре и новый день.
local function tend(player: Player, session: Session, now: number)
	session.profile.stats.time += 1
	if now >= session.freeAt then
		session.freeAt = now + PetRules.FREE_TIME
		PetRules.addFree(session.profile, 1)
		announce(player, session)
	end
	local fresh = Quests.roll(session.profile.quests, today())
	local gift = PetRules.daily(session.profile, today(), vip(session))
	if gift > 0 or fresh then
		announce(player, session, { gift = gift, streak = session.profile.streak })
	end
end

-- Раз в секунду: подарки, раз в минуту сохранение.
task.spawn(function()
	local nextSave = os.clock() + SAVE_EVERY
	while true do
		task.wait(1)
		local now = os.clock()
		local saving = now >= nextSave
		if saving then
			nextSave = now + SAVE_EVERY
		end
		for player, session in sessions do
			-- Ошибка у одного игрока не должна остановить сохранения у всех.
			local ok, why = pcall(tend, player, session, now)
			if not ok then
				warn("Сбой у одного игрока: " .. tostring(why))
			end
			if saving then
				task.spawn(function()
					if save(player, session, false) and session.saves then
						Top.post(player, session.profile)
					end
				end)
			end
		end
	end
end)

-- Сервер закрывается: ждём все сохранения, и тех, кто уже вышел сам.
game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		task.spawn(leave, player)
	end
	local stop = os.clock() + 25
	while leaving > 0 and os.clock() < stop do
		task.wait(0.1)
	end
end)
