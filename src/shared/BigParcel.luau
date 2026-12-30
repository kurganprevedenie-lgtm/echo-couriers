-- «Общая посылка»: все игроки сервера вместе набирают доставки, потом у всех праздник и монеты.
-- Без Roblox API, тест tests/bigparcel.luau. Считает сервер (Pets.server.luau), праздник рисует src/client/Party.luau.
export type State = { count: number, goal: number, round: number }

local BigParcel = { COINS = 60, BASE = 10, EACH = 10 } -- монеты каждому, доставок на пустой сервер и ещё за каждого игрока

function BigParcel.goal(players: number): number
	return BigParcel.BASE + BigParcel.EACH * math.clamp(players, 1, 12)
end

function BigParcel.new(players: number): State
	return { count = 0, goal = BigParcel.goal(players), round = 1 }
end

-- Кто-то довёз посылку. Возвращает: сказать ли игрокам, сколько набрано (каждая четверть), и пора ли праздновать.
function BigParcel.add(s: State, players: number): (boolean, boolean)
	s.goal = math.max(math.min(s.goal, BigParcel.goal(players)), s.count + 1) -- кто-то вышел: остальным не должно стать труднее
	local before = s.count * 4 // s.goal
	s.count += 1
	if s.count >= s.goal then
		return true, true
	end
	return s.count * 4 // s.goal > before, false
end

-- Праздник прошёл, начинаем новую посылку.
function BigParcel.next(s: State, players: number)
	s.count, s.goal, s.round = 0, BigParcel.goal(players), s.round + 1
end

return BigParcel
