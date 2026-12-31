-- Что видит камера (klarik9107): чего нет на экране, то не двигаем, телефону легче. Без Roblox API, тест tests/sight.luau.
-- Для игры готовая обёртка src/client/Eye.luau: она раз в кадр берёт настоящую камеру.
export type Sight = { p: { number }, look: { number }, right: { number }, up: { number }, wide: number, tall: number, sideR: number, upR: number }

local Sight = {}

-- p: где камера. look, right, up: её оси. fov: угол по высоте в градусах, aspect: ширина экрана к высоте.
function Sight.new(p: { number }, look: { number }, right: { number }, up: { number }, fov: number, aspect: number): Sight
	local tall = math.tan(math.rad(fov) / 2)
	local wide = tall * aspect
	return { p = p, look = look, right = right, up = up, wide = wide, tall = tall, sideR = math.sqrt(1 + wide * wide), upR = math.sqrt(1 + tall * tall) }
end

-- Попадает ли на экран шар с центром в точке и радиусом r.
function Sight.sees(s: Sight, x: number, y: number, z: number, r: number): boolean
	local dx, dy, dz = x - s.p[1], y - s.p[2], z - s.p[3]
	local deep = dx * s.look[1] + dy * s.look[2] + dz * s.look[3]
	if deep < -r then
		return false
	end
	local side = math.abs(dx * s.right[1] + dy * s.right[2] + dz * s.right[3])
	if side > deep * s.wide + r * s.sideR then
		return false
	end
	local high = math.abs(dx * s.up[1] + dy * s.up[2] + dz * s.up[3])
	return high <= deep * s.tall + r * s.upR
end

return Sight
