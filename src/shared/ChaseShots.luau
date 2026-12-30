-- Где стоит камера «Облавы» до старта и в конце, если считать от водителя (klarik9107). Без Roblox API, тест tests/chasestage.luau.
local Shots = {}

local function sway(t: number, calm: boolean): number
	return if calm then 0 else math.sin(t * 0.35) * 0.45 -- медленно качается из стороны в сторону
end

function Shots.ready(t: number, calm: boolean): { number }
	local a = sway(t, calm)
	return { math.sin(a) * 21, 11, math.cos(a) * 21 }
end

-- На сколько сдвинуть камеру в конце, чтобы карточка итога не закрывала водителя. right и up в точках экрана.
function Shots.aside(right: number, up: number, height: number): (number, number)
	local stud = 42 / height -- столько studs в одной точке экрана на этом расстоянии
	return math.clamp(-right * stud, -12, 12), math.clamp(up * stud * 1.3, 0, 9)
end

-- В конце камера высоко: иначе водителя закроет дом.
function Shots.over(t: number, calm: boolean): { number }
	local a = sway(t, calm)
	return { math.sin(a) * 19, 25, math.cos(a) * 19 }
end

return Shots
