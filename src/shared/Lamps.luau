-- Фонарики у дорог (klarik9107): где стоят и насколько ярко горят. Без Roblox API, тест tests/lamps.luau.
-- Модели src/client/LampModels.luau, показывает src/client/LampView.client.luau. Не твёрдые и не на пути.
local Level = require("./Level") :: any
local Decor = require("./Decor")
local Doorstep = require("./Doorstep")
local Festive = require("./Festive")

export type Spot = { x: number, z: number, yaw: number, n: number }
local Lamps = {
	MAX = 26, -- фонариков на карте
	POOLS = 8, -- световых пятен на дороге сразу
	AHEAD = 40, -- за сколько studs до машины фонарик загорается
	BEHIND = 16, -- и на сколько позади ещё горит
	ECHO = 13,
	GOAL = 24,
	SPEED = 62, -- волна после доставки, studs в секунду
	WAVE = 2.4, -- сколько секунд она бежит
	HIT = 0.9, -- сколько секунд огни притухают от удара
	-- Цвет огня у каждой карты: тёплый там, где дорога холодная, и наоборот.
	color = {
		dock = { 255, 190, 96 }, moscow = { 255, 208, 122 }, garden = { 255, 226, 120 }, abyss = { 120, 255, 226 },
		village = { 255, 184, 92 }, kitchen = { 255, 206, 130 }, attic = { 255, 196, 110 }, mine = { 190, 150, 255 },
		aul = { 255, 176, 84 }, iceport = { 150, 230, 255 }, volcano = { 255, 140, 64 }, airport = { 120, 200, 255 }, lunapark = { 255, 140, 220 },
	} :: { [string]: { number } },
}

local function near(list: { any }, x: number, z: number, gap: number): boolean
	for _, p in list do
		if (p.x - x) ^ 2 + (p.z - z) ^ 2 < gap * gap then
			return true
		end
	end
	return false
end

-- known: места мелочей карты (Decor.all), чтобы фонарик не вырос из бочки. Все фонарики раскиданы по карте ровно.
function Lamps.spots(known: Decor.Known): { Spot }
	local keep = {}
	for i, r in Level.routes do
		for _, p in { { r.sx, r.sz }, { r.cx, r.cz }, { r.gx, r.gz } } do
			table.insert(keep, { x = p[1], z = p[2] })
		end
		local d = Doorstep.find(Level, i)
		table.insert(keep, { x = d.doorX, z = d.doorZ })
		table.insert(keep, { x = d.x, z = d.z })
	end
	for _, s in Festive.spots(Level) do
		table.insert(keep, { x = s.x, z = s.z })
	end
	local half = Level.size / 2 - 4
	local all: { Spot } = {}
	for i = 2, #known.ways, 2 do
		local p = known.ways[i]
		for _, side in { 1, -1 } do
			local x, z = p.x + math.cos(p.yaw) * 5.6 * side, p.z - math.sin(p.yaw) * 5.6 * side
			if math.max(math.abs(x), math.abs(z)) < half and not near(all, x, z, 15) and not Level.blocked(x, z, 1.7) and not near(keep, x, z, 6.5)
				and not near(known.edges, x, z, 4) and not near(known.walls, x, z, 4) and not near(known.ways, x, z, 4.6)
				and not Decor.moving(x, z) and not Level.floating(x, z) and Level.terrainAt(x, z) ~= "ice" then
				table.insert(all, { x = x, z = z, yaw = p.yaw, n = 0 })
			end
		end
	end
	local list = {}
	local count = math.min(#all, Lamps.MAX)
	for i = 1, count do
		local s = all[math.floor((i - 1) * #all / count) + 1]
		s.n = i
		table.insert(list, s)
	end
	return list
end

-- Сила фонариков по темноте: днём спят, в сумерках просыпаются.
function Lamps.power(dark: number): number
	return math.clamp((dark - 0.2) / 0.4, 0, 1)
end

-- Насколько ярко гореть. gap: до машины, ahead: 1 прямо перед ней, -1 позади. echo и goal: до ближайшего эхо и до точки доставки.
-- Второе число: чей это свет.
function Lamps.want(power: number, gap: number, ahead: number, echo: number, goal: number): (number, string)
	local reach = Lamps.BEHIND + (Lamps.AHEAD - Lamps.BEHIND) * math.clamp((ahead + 1) / 2, 0, 1)
	local mine = math.clamp((reach - gap) / 10, 0, 1)
	local rest = 0.22
	if goal < Lamps.GOAL then
		return math.max(0.7, mine) * power, "goal"
	elseif echo < Lamps.ECHO and echo < gap then
		return math.max(0.75, mine) * power, "echo"
	end
	return (rest + (1 - rest) * mine) * power, "road"
end

-- Загорается быстро, гаснет медленно: за машиной остаётся светлый хвост.
function Lamps.step(glow: number, want: number, dt: number): number
	return if want > glow then math.min(glow + dt * 5, want) else math.max(glow - dt * 0.6, want)
end

-- Волна после доставки: насколько фонарик в gap studs от машины вспыхнул через age секунд. Бежит и днём.
function Lamps.wave(gap: number, age: number): number
	if age < 0 or age > Lamps.WAVE then
		return 0
	end
	local late = age - gap / Lamps.SPEED
	return if late < 0 then 0 else math.clamp(1 - late / 0.8, 0, 1)
end

-- Удар: огни рядом один раз мягко притухают и возвращаются. Это не мигание, спокойному режиму хватает половины.
function Lamps.hit(gap: number, age: number, calm: boolean): number
	if age < 0 or age > Lamps.HIT or gap > 34 then
		return 1
	end
	return 1 - math.sin(age / Lamps.HIT * math.pi) * (if calm then 0.3 else 0.75)
end

return Lamps
