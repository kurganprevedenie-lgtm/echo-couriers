-- Что делает питомец рядом с машиной (klarik9107): прячется от дождя, отряхивается, ловит мотыльков, играет, спит у фонаря.
-- Без Roblox API, тест tests/pettrip.luau. Показывает src/client/PetFollow.client.luau.
export type Look = {
	rain: boolean, snow: boolean, dark: number, speed: number, -- погода, темнота 0..1, скорость машины
	house: number, friend: number, lamp: number, card: number, -- как далеко украшенный дом, житель, фонарь и открытка
	i: number, -- первый питомец или второй: они заняты разным
}
export type State = { rest: number, wet: number, shake: number, cheer: number, cheered: boolean, kind: string }
local PetTrip = { SLEEP = 9, HOUSE = 15, FRIEND = 13, LAMP = 14, CARD = 30 }

function PetTrip.new(): State
	return { rest = 0, wet = 0, shake = 0, cheer = 0, cheered = false, kind = "run" }
end

-- Возвращает занятие: run рядом с машиной, hide под машиной, shake отряхивается, cheer радуется дому,
-- hint смотрит на открытку, moth ловит мотыльков, play играет с жителем, lamp спит у фонаря, stay просто сидит.
function PetTrip.step(s: State, l: Look, dt: number): string
	local quick = l.speed > 4
	s.rest = if quick then 0 else s.rest + dt
	if l.house > PetTrip.HOUSE + 8 then
		s.cheered = false
	end
	s.cheer = math.max(s.cheer - dt, 0)
	if l.house < PetTrip.HOUSE and not s.cheered then
		s.cheered, s.cheer = true, 1.8
	end
	if l.rain then
		s.wet = math.min(s.wet + dt * (if s.kind == "hide" then 0.05 else 0.25), 1)
	end
	local dry = not l.rain and s.wet > 0.4
	if s.shake > 0 then
		s.shake -= dt
		if s.shake <= 0 then
			s.wet = 0
		end
	elseif dry or s.kind == "hide" and quick and s.wet > 0.4 then
		s.shake = 0.9
	end
	if s.shake > 0 then
		s.kind = "shake"
	elseif s.cheer > 0 then
		s.kind = "cheer"
	elseif quick then
		s.kind = "run"
	elseif l.rain then
		s.kind = "hide"
	elseif s.rest < 0.7 then
		s.kind = "stay"
	elseif l.card < PetTrip.CARD and s.rest < 5 then
		s.kind = "hint"
	elseif s.rest > PetTrip.SLEEP then
		s.kind = if l.dark > 0.35 and l.lamp < PetTrip.LAMP then "lamp" else "stay"
	elseif l.friend < PetTrip.FRIEND and l.i == 1 then
		s.kind = "play"
	elseif l.dark > 0.35 and s.rest > 1.5 then
		s.kind = "moth"
	else
		s.kind = "stay"
	end
	return s.kind
end

-- Где стоять относительно машины: вправо, вперёд. Только для занятий у самой машины.
function PetTrip.spot(kind: string, i: number, t: number): (number, number)
	local side = if i == 1 then 1 else -1
	if kind == "hide" then
		return side * 0.75, -0.3
	elseif kind == "moth" then -- скачет перед фарами
		return side * 1.6 + math.sin(t * 1.7 + i * 2) * 1.8, 6.2 + math.sin(t * 2.3 + i) * 1.2
	end
	return side * 4.4, -2.6
end

return PetTrip
