-- Как эхо здоровается и показывает себя (klarik9107). Только вид. Без Roblox API, тест tests/echoshow.luau.
-- Рисует src/client/EchoView.client.luau, поклон ставит Costume.client.luau.
export type Meet = { bow: number, met: boolean, was: { number }? } -- bow: сколько ещё кланяться
local EchoShow = { BOW = 0.8, HELLO = 13, GLOW = 15, JUMP = 14 }

-- Цвет каждой поездки свой: по нему видно, чей это шлейф и флажок. Соседние по номеру непохожи.
local COLORS = { { 255, 120, 110 }, { 90, 190, 255 }, { 255, 205, 90 }, { 150, 120, 255 }, { 110, 225, 150 }, { 255, 140, 200 } }
function EchoShow.color(index: number): { number }
	return COLORS[(index - 1) % #COLORS + 1]
end

function EchoShow.new(): Meet
	return { bow = 0, met = false, was = nil }
end

-- Шаг. gap: расстояние до машины игрока. Возвращает true, если эхо перенеслось на старт новой поездки.
function EchoShow.step(m: Meet, x: number, z: number, gap: number, dt: number): boolean
	m.bow = math.max(m.bow - dt, 0)
	local was = m.was
	local moved = if was then math.sqrt((x - was[1]) ^ 2 + (z - was[2]) ^ 2) else 0
	m.was = { x, z }
	if moved > EchoShow.JUMP then
		m.met = false
		return true
	end
	if gap > EchoShow.HELLO * 1.6 then
		m.met = false
	elseif gap < EchoShow.HELLO and not m.met then
		m.met, m.bow = true, EchoShow.BOW
	end
	return false
end

-- Наклон при поклоне: вперёд и обратно.
function EchoShow.pitch(m: Meet): number
	return if m.bow > 0 then -0.34 * math.sin((1 - m.bow / EchoShow.BOW) * math.pi) else 0
end

-- Обводка близкого эха: чем ближе, тем виднее. 1: не видна.
function EchoShow.edge(gap: number): number
	return math.clamp(0.35 + (gap - 5) / (EchoShow.GLOW - 5) * 0.65, 0.35, 1)
end

return EchoShow
