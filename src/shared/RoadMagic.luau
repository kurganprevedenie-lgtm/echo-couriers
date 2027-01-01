-- Живая дорога (klarik9107): за машиной из дороги выскакивает цветная дорожка, а по бокам вырастают огромные предметы карты и уходят обратно.
-- Только картинка и только позади машины, поэтому путь не закрывает. Без Roblox API, тест tests/roadmagic.luau.
local RoadMagic = {
	STEP = 3.3, -- через сколько studs новый ряд плиток
	ROWS = 20, -- столько рядов по две плитки
	LIFE = 1.1, -- короткий след: плитки быстро гаснут после проезда
	SIDE = 1.7, -- плитка от середины следа
	EVERY = 8, -- через сколько studs вырастает предмет, слева и справа по очереди
	SPROUTS = 11, -- столько предметов сразу
	STAY = 2.5, -- секунд живёт предмет
	AWAY = 6, -- предмет от середины следа
	BACK = 4, -- всё появляется на столько позади середины машины
	JUMP = 7, -- шаг длиннее: машину переставили, дорожку не рисуем
	-- Плитка: petal лепесток, gem ромб, disc монетка.
	tile = { dock = "gem", moscow = "gem", garden = "petal", abyss = "disc", village = "petal", kitchen = "disc", attic = "disc", mine = "gem", aul = "petal", iceport = "gem", volcano = "petal", airport = "gem", lunapark = "disc" } :: { [string]: string },
}

-- Плитка: размер (0..1.2) и высота над дорогой. dash: на рывке выше и шире.
function RoadMagic.pad(age: number, dash: boolean, calm: boolean): (number, number)
	if age < 0 or age >= RoadMagic.LIFE then
		return 0, 0
	end
	local grow = math.min(age / 0.16, 1)
	local gone = math.clamp((RoadMagic.LIFE - age) / 0.5, 0, 1)
	local hop = if calm then 0 else math.sin(math.clamp(age / 0.42, 0, 1) * math.pi) * (if dash then 2 else 0.9)
	return grow * gone * (if dash then 1.3 else 1), hop
end

-- Предмет у дороги: рост (0..1.15) и поворот. Вырастает с пружиной, стоит, уходит в землю.
function RoadMagic.sprout(age: number, calm: boolean): (number, number)
	if age < 0 or age >= RoadMagic.STAY then
		return 0, 0
	end
	local up = math.min(age / 0.35, 1)
	local spring = if calm or age < 0.35 then 0 else math.cos((age - 0.35) * 16) * 0.16 * math.exp(-(age - 0.35) * 5)
	local down = math.clamp((RoadMagic.STAY - age) / 0.4, 0, 1)
	return (up * up * (3 - 2 * up) + spring) * down, if calm then 0 else (1 - up) * 5
end

return RoadMagic
