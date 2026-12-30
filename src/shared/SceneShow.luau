-- Сцена после доставки (klarik9107): три облёта камеры, крупный план в момент радости, общее фото, пружинка у коробки.
-- Без Roblox API, тест tests/sceneshow.luau. Рисует src/client/SceneExtras.luau, зовёт Cutscene.luau.
local SceneShow = { OPEN = 1.5, JOY = 2.3, JOYEND = 3.5, GROUP = 4.6, PHOTO = 5.45, GUESTS = 5 }

local sin, cos, abs, exp, pi = math.sin, math.cos, math.abs, math.exp, math.pi

local function glide(t: number, a: number, b: number): number
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
SceneShow.glide = glide

-- Облёты: вбок, вверх, назад от персонажа. come: подлёт 0..1.
local FLIGHTS = {
	function(t, come) return -6 * (1 - come) + sin(t * 0.55 - 1) * 5, 2.6 + 2.4 * come, 19 - 3.8 * come - 0.35 * t end, -- низко и по дуге
	function(t, come) return 9 * (1 - come) - sin(t * 0.6 - 0.9) * 5.5, 6.4 - 1.2 * come, 21 - 5.4 * come - 0.3 * t end, -- с другой стороны
	function(t, come) return sin(t * 0.9) * 2.4, 12 - 7.6 * come, 23 - 7.2 * come - 0.35 * t end, -- кран: сверху вниз
} :: { (number, number) -> (number, number, number) }
SceneShow.FLIGHTS = #FLIGHTS

-- Где камера и на какой высоте смотрит. index: номер поездки, tall: рост персонажа.
function SceneShow.camera(index: number, t: number, tall: number): (number, number, number, number)
	local side, up, far = FLIGHTS[(index - 1) % #FLIGHTS + 1](t, glide(t, 0, 1.3))
	local look = 3.6
	-- Крупный план: лицо в момент радости.
	local near = glide(t, SceneShow.JOY - 0.5, SceneShow.JOY) * (1 - glide(t, SceneShow.JOYEND, SceneShow.JOYEND + 0.7))
	side += (side * 0.35 - side) * near
	up += (tall * 0.8 - up) * near
	far += (tall * 1.05 + 3.2 - far) * near
	look += (tall * 0.74 - look) * near
	-- Общее фото: камера отъезжает и встаёт ровно.
	local wide = glide(t, SceneShow.GROUP - 0.3, SceneShow.GROUP + 0.5)
	return side * (1 - wide), up + (5 - up) * wide, far + (17.5 - far) * wide, look + (3.4 - look) * wide
end

-- Сосед номер i: стоит сзади и хлопает, к фото подходит ближе. Возвращает x, z и идёт ли (0..1).
local BACK = { { -9.6, 4.6 }, { 9.4, 5 }, { -6.4, 6.6 }, { 6.2, 7 }, { -12.4, 6 } }
local CLOSE = { { -4.4, 1.6 }, { 4.2, 2.2 }, { -2.4, 3.6 }, { 2.2, 3.8 }, { -6.6, 3 } }
function SceneShow.guest(i: number, t: number): (number, number, number)
	local k = glide(t, SceneShow.GROUP - 0.4, SceneShow.GROUP + 0.4)
	local a, b = BACK[i], CLOSE[i]
	return a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, if k > 0 and k < 1 then sin(k * pi) else 0
end

-- Крышка коробки на пружине: распахивается, качается и успокаивается.
function SceneShow.lid(t: number): number
	local s = t - SceneShow.OPEN
	return if s <= 0 then 0 else 1 - exp(-5 * s) * cos(13 * s)
end

-- Содержимое играет по-своему: подпрыгивает, крутится или качается. Возвращает высоту, поворот, наклон и размер.
function SceneShow.toy(id: string, t: number): (number, number, number, number)
	local n = 0
	for i = 1, #id do
		n = (n * 7 + string.byte(id, i)) % 997
	end
	local s = math.max(t - SceneShow.OPEN - 0.8, 0)
	local live = math.min(s * 2, 1)
	local kind = n % 3
	if kind == 0 then
		return abs(sin(s * 5)) * 0.9 * live, sin(s * 1.1) * 0.6, 0, 1 - abs(cos(s * 5)) * 0.08 * live -- прыгает
	elseif kind == 1 then
		return sin(s * 2.4) * 0.2 * live, s * 3.2, 0, 1 + sin(s * 6) * 0.05 * live -- кружится и дышит
	end
	return sin(s * 2.4) * 0.14 * live, sin(s * 1.1) * 0.6, sin(s * 7) * 0.3 * live, 1 -- звенит, качаясь
end

-- Конфетти номер i: место, поворот. nil: ещё не вылетело. gravity отрицательная: падает, иначе всплывает.
function SceneShow.confetti(i: number, t: number, rises: boolean): (number?, number, number, number)
	local s = t - SceneShow.OPEN - i % 7 * 0.16
	if s <= 0 then
		return nil, 0, 0, 0
	end
	local x, z = (i * 0.618 % 1 - 0.5) * 21, (i * 0.7549 % 1) * 9 - 3.5
	local fall = (s * (2.2 + i % 4 * 0.4) + i * 0.31) % 9
	return x + sin(s * 2 + i) * 0.6, if rises then 0.4 + fall else 9.4 - fall, z, s * 3 + i
end

return SceneShow
