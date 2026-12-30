-- Правила очков «Облавы»: виды посылок, серия сдач, сложность и звёзды. Без Roblox API, тест tests/chase.luau.
local Rules = {}

export type Kind = { name: string, value: number, weight: number, hint: string? }
export type Cargo = { kind: string, broken: boolean?, due: number?, double: boolean? } -- due: до какой секунды срочную ждут
export type Score = { points: number, streak: number, best: number, soldAt: number, near: number, cracked: number, late: number, wait: number? } -- wait: лишние секунды серии

-- weight: во сколько обычных посылок обходится скорость робота.
Rules.KINDS = {
	usual = { name = "Посылка", value = 100, weight = 1 },
	gold = { name = "Золотая посылка", value = 300, weight = 1, hint = "Золотая! Втрое дороже" },
	fragile = { name = "Хрупкая посылка", value = 200, weight = 1, hint = "Хрупкая: не бейся о стены!" },
	heavy = { name = "Тяжёлая посылка", value = 250, weight = 3, hint = "Тяжёлая: робот едет медленнее" },
	urgent = { name = "Срочная посылка", value = 100, weight = 1, hint = "Срочная: 40 секунд до склада!" },
} :: { [string]: Kind }
Rules.URGENT_TIME = 40
Rules.URGENT_VALUE = 300 -- столько стоит срочная, если успеть
Rules.BROKEN = 0.25 -- какая часть цены остаётся у треснувшей
Rules.STREAK_TIME = 30 -- столько секунд ждёт серия
Rules.STREAK_STEP = 0.25
Rules.STREAK_MAX = 2
Rules.NEAR = 25 -- очки «На волоске»
Rules.NEAR_GAP = 4 -- насколько близко должен проехать дрон

-- drones и speed умножают число дронов и их скорость, points умножает очки.
export type Level = { id: string, name: string, about: string, drones: number, speed: number, lives: number, points: number }
Rules.LEVELS = {
	{ id = "easy", name = "Лёгкая", about = "4 жизни, дронов мало", drones = 0.6, speed = 0.85, lives = 4, points = 0.8 },
	{ id = "normal", name = "Обычная", about = "3 жизни", drones = 1, speed = 1, lives = 3, points = 1 },
	{ id = "hard", name = "Жёсткая", about = "2 жизни, очков в полтора раза больше", drones = 1.15, speed = 1.06, lives = 2, points = 1.5 },
} :: { Level }

-- Какие посылки лежат на карте: особые распределены ровно, их число всегда одно и то же.
local PATTERN = { "usual", "fragile", "usual", "heavy", "usual", "urgent", "usual", "fragile", "usual", "gold" }
function Rules.deal(total: number): { string }
	local result = {}
	for n = 1, total do
		result[n] = PATTERN[(n - 1) % #PATTERN + 1]
	end
	return result
end

function Rules.new(): Score
	return { points = 0, streak = 0, best = 0, soldAt = -math.huge, near = 0, cracked = 0, late = 0 }
end

-- Сколько стоит одна посылка сейчас, без серии.
function Rules.value(cargo: Cargo, clock: number): number
	if cargo.double then -- взята в районе, где шли двойные очки
		return 2 * Rules.value({ kind = cargo.kind, broken = cargo.broken, due = cargo.due }, clock)
	end
	if cargo.kind == "urgent" then
		return if cargo.due and clock <= cargo.due then Rules.URGENT_VALUE else Rules.KINDS.urgent.value
	end
	local value = Rules.KINDS[cargo.kind].value
	return if cargo.broken then value * Rules.BROKEN else value
end

-- Надбавка за полный кузов: одна посылка x1, пять посылок x1.4.
function Rules.bulk(count: number): number
	return 1 + 0.1 * math.max(count - 1, 0)
end

function Rules.multiplier(streak: number): number
	return math.min(1 + Rules.STREAK_STEP * math.max(streak - 1, 0), Rules.STREAK_MAX)
end

-- Сколько секунд ещё ждёт серия. 0: серии нет.
function Rules.streakLeft(score: Score, clock: number): number
	return if score.streak > 0 then math.max(score.soldAt + Rules.STREAK_TIME + (score.wait or 0) - clock, 0) else 0
end

-- Сдача на склад. Меняет счёт, возвращает заработанные очки.
function Rules.sell(score: Score, cargo: { Cargo }, clock: number, level: Level): number
	if #cargo == 0 then
		return 0
	end
	score.streak = if Rules.streakLeft(score, clock) > 0 then score.streak + 1 else 1
	score.best = math.max(score.best, score.streak)
	score.soldAt = clock
	local sum = 0
	for _, c in cargo do
		sum += Rules.value(c, clock)
		if c.broken then
			score.cracked += 1
		elseif c.kind == "urgent" and not (c.due and clock <= c.due) then
			score.late += 1
		end
	end
	local earned = math.floor(sum * Rules.bulk(#cargo) * Rules.multiplier(score.streak) * level.points + 0.5)
	score.points += earned
	return earned
end

-- times: во сколько раз дороже, зависит от водителя (ChaseCrew.luau).
function Rules.near(score: Score, level: Level, times: number?): number
	local earned = math.floor(Rules.NEAR * level.points * (times or 1) + 0.5)
	score.near += 1
	score.points += earned
	return earned
end

-- Рывком оглушил дрона сзади.
Rules.STUN = 50
function Rules.stun(score: Score, level: Level): number
	local earned = math.floor(Rules.STUN * level.points + 0.5)
	score.points += earned
	return earned
end

-- Удар о стену: хрупкие посылки трескаются. Возвращает, сколько треснуло.
function Rules.crack(cargo: { Cargo }): number
	local count = 0
	for _, c in cargo do
		if c.kind == "fragile" and not c.broken then
			c.broken = true
			count += 1
		end
	end
	return count
end

-- Во сколько раз груз замедляет робота. Медленнее 70% не бывает: иначе от дронов не уйти.
-- strong: водителю тяжёлые посылки нипочём.
function Rules.load(cargo: { Cargo }, strong: boolean?): number
	local weight = 0
	for _, c in cargo do
		weight += if strong then 1 else Rules.KINDS[c.kind].weight
	end
	return math.max(1 - 0.05 * weight, 0.7)
end

-- Цена всех посылок карты без надбавок: от неё считаются звёзды.
function Rules.base(total: number): number
	local sum = 0
	for _, kind in Rules.deal(total) do
		sum += if kind == "urgent" then Rules.URGENT_VALUE else Rules.KINDS[kind].value
	end
	return sum
end

-- Звёзды: победа 1, хорошая 2, отличная 3. Без победы звёзд нет.
Rules.STARS = { 0, 1.15, 1.6 }
function Rules.stars(score: Score, won: boolean, total: number, level: Level): number
	if not won then
		return 0
	end
	local share = score.points / (Rules.base(total) * level.points)
	local stars = 1
	for n = 2, 3 do
		if share >= Rules.STARS[n] then
			stars = n
		end
	end
	return stars
end

-- 12345 -> «12 345»
function Rules.write(number: number): string
	local text = tostring(math.floor(number))
	local result = ""
	while #text > 3 do
		result = " " .. string.sub(text, -3) .. result
		text = string.sub(text, 1, -4)
	end
	return text .. result
end

return Rules
