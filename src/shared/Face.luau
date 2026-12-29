-- Живые лица персонажей в сценах: когда моргнуть, куда глянуть, как открыт рот. Только числа, без Roblox API: тест tests/face.luau.
-- Детали лица на модели находит и двигает src/client/FaceRig.luau.
local Face = { SPEED = 26 } -- столько букв в секунду появляется и произносится

local function fract(x: number): number
	return x - math.floor(x)
end

-- Глаза закрыты? seed: чтобы персонажи моргали вразнобой. Раз в три секунды, иногда дважды подряд.
function Face.blink(t: number, seed: number): boolean
	local round = t / 2.9 + seed * 0.37
	local k = fract(round) * 2.9
	return k < 0.13 or (math.floor(round) % 3 == 1 and k > 0.26 and k < 0.38)
end

-- Взгляд от -1 (влево) до 1 (вправо). Чаще смотрит прямо на игрока.
function Face.look(t: number, seed: number): number
	local k = fract(t / 4.3 + seed * 0.21) * 4.3
	if k < 2.6 then
		return 0
	end
	local side = if math.floor(t / 4.3 + seed * 0.21) % 2 == 0 then 1 else -1
	return side * math.clamp(math.min((k - 2.6) * 7, (4.3 - k) * 7), 0, 1)
end

-- Сколько букв уже сказано.
function Face.letters(t: number, from: number, total: number): number
	return math.clamp(math.floor((t - from) * Face.SPEED), 0, total)
end

-- Насколько открыт рот: 0 закрыт, 1 открыт. Говорит, пока появляются буквы.
function Face.talk(t: number, from: number, total: number): number
	if t < from or t > from + total / Face.SPEED then
		return 0
	end
	return math.abs(math.sin((t - from) * 13)) * (0.65 + 0.35 * math.sin(t * 5.3))
end

return Face
