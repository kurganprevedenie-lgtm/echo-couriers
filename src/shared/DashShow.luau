-- Рывок на вид (klarik9107): машина каждый раз делает новый трюк, от неё бежит волна, сзади огонь и цветные копии.
-- Только картинка: скорость, путь и удары считает Driving.luau. Без Roblox API, тест tests/dashshow.luau. Рисует src/client/DashView.client.luau.
local DashShow = {
	LONG = 0.8, -- секунд длится трюк
	list = { "wheelie", "roll", "leap", "flip" }, -- по очереди: на дыбы, бочка, прыжок, сальто
	RING = 14, -- брусков в волне
	RINGTIME = 0.45,
	GHOSTS = 5, -- цветных копий машины
	STEP = 0.065, -- через сколько секунд новая копия
	FADE = 0.55, -- секунд она тает
	FIRE = 0.6, -- секунд горит огонь
	DUST = 10, -- клубов при приземлении
	PUFF = 0.5,
}

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- Какой трюк по счёту. high: машину и так подбросило, крутить её нельзя.
function DashShow.which(count: number, calm: boolean, high: boolean): string
	if calm or high then
		return "wheelie"
	end
	return DashShow.list[(count - 1) % #DashShow.list + 1]
end

-- Поза: подъём, наклон носа, вращение вбок. В начале и в конце всё ровно ноль.
function DashShow.pose(kind: string, age: number, calm: boolean): (number, number, number)
	local k = age / DashShow.LONG
	if k <= 0 or k >= 1 then
		return 0, 0, 0
	end
	local arc = 4 * k * (1 - k)
	if kind == "roll" then
		return 2.7 * arc, 0.12 * math.sin(k * math.pi), smooth((k - 0.08) / 0.8) * math.pi * 2
	elseif kind == "flip" then
		return 3.4 * arc, smooth((k - 0.08) / 0.82) * math.pi * 2, 0
	elseif kind == "leap" then
		return 3 * arc, 0.42 * math.sin(k * math.pi * 2), 0.16 * math.sin(k * math.pi * 3) * (1 - k)
	end
	-- На дыбы: быстро вверх, чуть держит, мягко вниз.
	local up = smooth(k / 0.22) * (1 - smooth((k - 0.5) / 0.5))
	return 0, up * (if calm then 0.16 else 0.62), if calm then 0 else math.sin(k * 18) * 0.05 * up
end

-- Машина в воздухе и упадёт: нужны клубы пыли.
function DashShow.lands(kind: string): boolean
	return kind ~= "wheelie"
end

-- Волна: радиус и толщина бруска 0..1.
function DashShow.ring(age: number): (number, number)
	local k = age / DashShow.RINGTIME
	if k < 0 or k > 1 then
		return 0, 0
	end
	return 2 + 8 * (1 - (1 - k) ^ 2), 1 - k
end

-- Копия машины: размер 0..1.
function DashShow.ghost(age: number): number
	return if age < 0 or age > DashShow.FADE then 0 else 1 - (age / DashShow.FADE) ^ 2
end

-- Огонь: длина 0..1.4.
function DashShow.fire(age: number, clock: number, calm: boolean): number
	if age < 0 or age > DashShow.FIRE then
		return 0
	end
	local body = math.min(age / 0.06, 1) * (1 - smooth((age - 0.3) / 0.3))
	return body * (if calm then 0.6 else 1.15 + math.sin(clock * 55) * 0.2)
end

-- Клуб пыли i: насколько отлетел, высота, размер.
function DashShow.puff(age: number): (number, number, number)
	local k = age / DashShow.PUFF
	if k < 0 or k > 1 then
		return 0, 0, 0
	end
	return 1.8 + 3.4 * math.sqrt(k), 0.3 + 0.7 * k, (0.7 + 0.9 * k) * (1 - k * k)
end

return DashShow
