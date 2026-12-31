-- Жизнь в комнате сундука (klarik9107): что летает в воздухе, лучи по редкости, лампы, полка находок и плавный вход.
-- Без Roblox API, тест tests/roomshow.luau. Показывает src/client/RoomLife.client.luau.
export type Air = { mote: string, color: { number }, fall: number } -- что летает, какого цвета, сколько studs в секунду вниз (меньше нуля: вверх)
local RoomShow = { ENTER = 1.1, LAMP = 0.14, SHELF = 10, FOV = 70, WIDE = 96 }

RoomShow.air = {
	dock = { mote = "spark", color = { 120, 236, 255 }, fall = -0.5 },
	moscow = { mote = "snow", color = { 250, 252, 255 }, fall = 1.5 },
	garden = { mote = "petal", color = { 255, 176, 206 }, fall = 1.1 },
	abyss = { mote = "bubble", color = { 160, 240, 255 }, fall = -1.4 },
	village = { mote = "glow", color = { 255, 226, 120 }, fall = -0.3 },
	kitchen = { mote = "bubble", color = { 255, 214, 236 }, fall = -0.9 },
	attic = { mote = "dust", color = { 255, 232, 190 }, fall = 0.3 },
	iceport = { mote = "snow", color = { 214, 244, 255 }, fall = 1.2 },
	volcano = { mote = "spark", color = { 255, 140, 60 }, fall = -1.7 },
	airport = { mote = "dust", color = { 236, 246, 255 }, fall = 0.5 },
	lunapark = { mote = "star", color = { 255, 224, 130 }, fall = -0.4 },
	gold = { mote = "spark", color = { 255, 214, 90 }, fall = 0.8 },
} :: { [string]: Air }

-- Сколько прожекторов светит на питомца.
RoomShow.beams = { common = 1, rare = 2, shop = 3, epic = 4, legendary = 6 }

local function soft(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Лампа номер i загорается по очереди и чуть моргает при включении. Возвращает силу света 0..1.
function RoomShow.lamp(i: number, t: number): number
	local on = t - 0.25 - i * RoomShow.LAMP
	if on <= 0 then
		return 0
	elseif on < 0.12 then
		return 0.7
	elseif on < 0.2 then
		return 0.25
	end
	return 1
end

-- Угол камеры при входе: сначала широко, потом как обычно. В спокойном режиме стоит на месте.
function RoomShow.view(t: number, calm: boolean): number
	if calm or t >= RoomShow.ENTER then
		return RoomShow.FOV
	end
	local k = 1 - (1 - t / RoomShow.ENTER) ^ 3
	return RoomShow.WIDE + (RoomShow.FOV - RoomShow.WIDE) * k
end

-- Пылинка номер i: место в комнате (x, y, z от середины) и размер. Середину обходит, перед сундуком пусто.
function RoomShow.mote(i: number, t: number, fall: number): (number, number, number, number)
	local side = if i % 2 == 0 then 1 else -1
	local lane = (i * 0.618) % 1
	local span = 17
	local y = ((i * 5.3 - t * fall * (0.7 + lane * 0.6)) % span) - 1
	local x = side * (5 + lane * 15) + math.sin(t * 0.6 + i * 1.7) * 0.9
	local z = 3 + (i * 0.381 % 1) * 20 + math.cos(t * 0.5 + i) * 0.7
	local edge = math.min(y + 1, span - 1 - y) -- у пола и потолка тает, а не мигает
	return x, y, z, math.clamp(edge / 1.5, 0, 1)
end

-- Кто стоит на полке: сначала все питомцы этого сундука, у кого нет: тёмный силуэт. limit: сколько тянет телефон.
function RoomShow.shelf(pets: { any }, have: { [string]: any }, limit: number): { { id: string, found: boolean, x: number } }
	local found, dark = {}, {}
	for _, pet in pets do
		table.insert(if have[pet] then found else dark, pet)
	end
	for _, id in dark do
		table.insert(found, id)
	end
	local list, count = {}, math.min(#found, limit, RoomShow.SHELF)
	for i = 1, count do
		list[i] = { id = found[i], found = have[found[i]] ~= nil and have[found[i]] ~= false, x = (i - (count + 1) / 2) * 2.5 }
	end
	return list
end

-- Мелочь у сундука подпрыгивает вместе с ним. hop: как высоко сейчас сундук (0..0.6). Возвращает высоту и поворот.
function RoomShow.jump(i: number, hop: number, t: number): (number, number)
	local k = math.clamp(hop / 0.6, 0, 1)
	return k * (0.35 + i % 3 * 0.25), math.sin(t * 14 + i * 2) * k * 0.6
end

-- Глаза в щели сундука: куда смотрят (вбок) и открыты ли. Пока крышка приоткрыта, не прячутся.
function RoomShow.peek(t: number): (number, boolean)
	local look = math.sin(t * 0.9) + math.sin(t * 2.3) * 0.35
	return math.clamp(look, -1, 1), t % 3.1 > 0.14
end

-- Небо легендарного: сила сияния 0..1 до и после выхода питомца.
function RoomShow.sky(t: number, done: number?): number
	if done then
		return 0.55 + 0.45 * soft(done / 1.2)
	end
	return soft((t - 1) / 3) * 0.55
end

return RoomShow
