-- Большое событие смены (klarik9107): раз за смену мимо карты пролетает что-то удивительное. Без Roblox API, тест tests/mapevents.luau.
-- Рисует src/client/MapShow.client.luau, модели в ShowModels.luau. Только вид: летит за дорогой, у верхнего края экрана.
export type Event = {
	at: number, -- после какой части смены начинается, 0..1
	long: number, -- сколько секунд идёт
	kind: string, -- fly пролетает, burst вспышки в небе, glow сияние
	count: number, -- сколько летит, сколько вспышек или лент
	size: number,
	low: number?, -- на сколько ниже обычного: для высоких шаров
	wave: number, -- насколько качается в полёте
	trail: { { number } }?, -- цвета следа
	color: { { number } }?,
}
local MapEvents = { WIDE = 105, NORTH = 32, HIGH = 13 } -- откуда и докуда летит вбок, насколько севернее машины, на какой высоте

MapEvents.maps = {
	dock = { at = 0.45, long = 17, kind = "fly", count = 1, size = 1.7, wave = 0.4, trail = { { 120, 220, 255 } } }, -- грузовой корабль
	moscow = { at = 0.75, long = 12, kind = "burst", count = 14, size = 1, wave = 0, color = { { 255, 110, 110 }, { 255, 220, 110 }, { 130, 200, 255 }, { 150, 240, 150 } } }, -- салют
	garden = { at = 0.65, long = 20, kind = "fly", count = 3, size = 1, low = 5, wave = 1.2 }, -- шары-овощи
	abyss = { at = 0.4, long = 16, kind = "fly", count = 5, size = 1, wave = 1.4 }, -- скаты
	village = { at = 0.7, long = 14, kind = "fly", count = 2, size = 1.2, wave = 1.2 }, -- аист и кукурузник
	kitchen = { at = 0.55, long = 14, kind = "fly", count = 1, size = 1.5, wave = 1.8, trail = { { 255, 255, 255 } } }, -- чайник на пару
	attic = { at = 0.5, long = 13, kind = "fly", count = 3, size = 1.1, wave = 1.5 }, -- кукушки сбежали из часов
	mine = { at = 0.5, long = 13, kind = "fly", count = 6, size = 0.9, wave = 2 }, -- хрустальные летучие мыши
	aul = { at = 0.45, long = 15, kind = "fly", count = 3, size = 1.3, wave = 1.2 }, -- орлы
	iceport = { at = 0.25, long = 24, kind = "glow", count = 14, size = 1, wave = 2.4, color = { { 90, 255, 190 }, { 110, 210, 255 }, { 190, 140, 255 } } }, -- северное сияние
	volcano = { at = 0.7, long = 11, kind = "burst", count = 12, size = 1.2, wave = 0, color = { { 255, 140, 60 }, { 255, 215, 90 }, { 255, 130, 170 }, { 120, 220, 130 } } }, -- извержение конфетти
	airport = { at = 0.6, long = 12, kind = "fly", count = 3, size = 1.2, wave = 0.5, trail = { { 255, 120, 120 }, { 255, 255, 255 }, { 120, 180, 255 } } }, -- звено с цветным дымом
	lunapark = { at = 0.5, long = 11, kind = "fly", count = 1, size = 1.6, wave = 0.6, trail = { { 255, 240, 180 }, { 255, 160, 220 } } }, -- комета
} :: { [string]: Event }

-- Пора начинать? done: сколько поездок сделано, trips: сколько всего.
function MapEvents.due(id: string, done: number, trips: number): boolean
	local e = MapEvents.maps[id]
	return e ~= nil and done >= MapEvents.trip(id, trips)
end
-- После какой поездки начинается: не в первую и не в последнюю.
function MapEvents.trip(id: string, trips: number): number
	return math.clamp(math.floor(MapEvents.maps[id].at * trips + 0.5), 1, trips - 1)
end

-- Где летит номер i в момент t: вбок, вверх, вглубь (studs от места, куда смотрит камера) и крен.
function MapEvents.path(e: Event, i: number, t: number): (number, number, number, number)
	local k = t / e.long
	local row = i - 1
	local side = if row == 0 then 0 else (if row % 2 == 1 then 1 else -1) * math.ceil(row / 2)
	local lag = math.ceil(row / 2) * 11 -- клином: первый впереди
	local x = -MapEvents.WIDE + 2 * MapEvents.WIDE * k * 1.25 - lag
	local wave = math.sin(t * 1.3 + i * 1.7)
	return x, MapEvents.HIGH - (e.low or 0) + wave * e.wave + (row % 3) * 1.2, -MapEvents.NORTH + side * 3.4 + math.cos(t * 0.7 + i) * e.wave, wave * 0.1 * math.min(e.wave, 1.5)
end

-- Проявление: плавно в начале и в конце.
function MapEvents.fade(e: Event, t: number): number
	return math.clamp(math.min(t / 2.5, (e.long - t) / 2.5), 0, 1)
end

return MapEvents
