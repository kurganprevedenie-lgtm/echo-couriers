-- Подсказки первых трёх поездок. Без Roblox API: тест tests/lesson.luau, рисует UiHint.luau.
-- В каждой поездке одна подсказка на старте и одна в пути: больше ребёнок не прочитает.
export type Lesson = { active: boolean, done: { [string]: boolean }, step: string?, time: number }
export type Moment = {
	state: string, route: number, race: boolean, touch: boolean,
	turning: boolean, -- игрок рулит
	dashing: boolean, -- идёт рывок
	hit: boolean, -- только что задел эхо
}

local Config = require("./Config")

local Lesson = {
	TRIPS = 3, -- столько поездок игрок считается новичком
	READY = { "go", "echo", "cell" },
	-- У телефона рывка нет, поэтому там учим тормозить.
	DRIVE = { "turn", "goal", "dash" },
	DRIVE_TOUCH = { "turn", "goal", "brake" },
	TIME = { turn = 6, goal = 3, dash = 4, brake = 4, hit = 2.5 }, -- дольше этого подсказка в пути не висит
}

-- view: данные игрока с сервера. Сохранение не загрузилось: не знаем, новичок ли он, и не мешаем.
function Lesson.newcomer(view: any): boolean
	-- stored: сохранение настоящее. В Studio без него новичком не считаем, иначе меню никогда не увидеть.
	return view ~= nil and (view.stored == true or Config.TestNewcomer) and (view.trips or 0) < Lesson.TRIPS and (view.opened or 0) == 0
end

function Lesson.new(active: boolean): Lesson
	return { active = active, done = {}, step = nil, time = 0 }
end

-- Первая поездка учебная: батарея не тратится, пока посылка не доставлена.
function Lesson.freeTime(l: Lesson, route: number, race: boolean): boolean
	return l.active and not race and route == 1 and not l.done.first
end

function Lesson.delivered(l: Lesson)
	l.done.first = true
end

-- Пора ли звать к бесплатному сундуку: две посылки доставлены, сундук ещё ни разу не открывали.
function Lesson.invites(l: Lesson, view: any, route: number, state: string, race: boolean): boolean
	return l.active and not race and not l.done.invite and state == "ready" and route >= 3
		and view ~= nil and view.free > 0 and (view.opened or 0) == 0
end

-- Каждый кадр. Возвращает, какую подсказку показать, или nil.
function Lesson.update(l: Lesson, m: Moment, dt: number): string?
	local step: string? = nil
	-- Трюк объясняем всем один раз за вход: нужно эхо, поэтому со второй поездки. Новичку позже, у него там свои подсказки.
	if not m.race and m.state == "ready" and m.route >= (if l.active then Lesson.TRIPS + 1 else 2) then
		step = "trick"
	elseif l.active and not m.race then
		if m.state == "ready" then
			step = Lesson.READY[m.route]
		elseif m.state == "drive" then
			if m.hit and not l.done.hit then
				step = "hit"
			else
				step = (if m.touch then Lesson.DRIVE_TOUCH else Lesson.DRIVE)[m.route]
			end
			if l.step == "hit" and not l.done.hit then
				step = "hit" -- начатую подсказку про удар дочитываем
			end
		end
	end
	if step and l.done[step] then
		step = nil
	end
	if step ~= l.step then
		-- Подсказку на старте второй раз не показываем: игрок её уже прочитал и поехал.
		if l.step and m.state == "drive" and (l.step == "trick" or table.find(Lesson.READY, l.step)) then
			l.done[l.step] = true
		end
		l.step, l.time = step, 0
	end
	if not step then
		return nil
	end
	l.time += dt
	local limit = (Lesson.TIME :: any)[step]
	if limit and (l.time >= limit or (step == "turn" and m.turning and l.time > 0.8) or (step == "dash" and m.dashing)) then
		l.done[step] = true
	end
	return step
end

return Lesson
