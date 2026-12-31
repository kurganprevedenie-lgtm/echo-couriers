-- Какой сегодня праздник или сезон (klarik9107). Только вид, наград нет. Без Roblox API, тест tests/holiday.luau.
-- Выключить всё сразу: Holiday.ON = false. Посмотреть другой праздник: атрибут Holiday у workspace ("spring", "none").
local Holiday = { ON = true, KINDS = { "newyear", "space", "spring", "summer", "autumn" } }

-- Месяц и день начала и конца включительно. Кто выше, тот главнее.
local ROWS = {
	{ kind = "newyear", from = { 12, 20 }, to = { 1, 10 } }, -- через конец года
	{ kind = "space", from = { 4, 9 }, to = { 4, 15 } }, -- День космонавтики 12 апреля
	{ kind = "spring", from = { 3, 1 }, to = { 5, 31 } },
	{ kind = "summer", from = { 6, 1 }, to = { 8, 31 } },
	{ kind = "autumn", from = { 9, 1 }, to = { 11, 30 } },
}

-- Дата по секундам с 1970 года, время Москвы: праздник у всех начинается одновременно.
function Holiday.date(now: number): (number, number)
	local days = math.floor((now + 3 * 3600) / 86400) + 719468
	local era = days // 146097
	local doe = days - era * 146097
	local yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
	local doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
	local mp = (5 * doy + 2) // 153
	return if mp < 10 then mp + 3 else mp - 9, doy - (153 * mp + 2) // 5 + 1
end

-- Вид праздника или nil. want: просьба посмотреть другой праздник.
function Holiday.of(now: number, want: any?): string?
	if not Holiday.ON or want == "none" then
		return nil
	elseif type(want) == "string" and table.find(Holiday.KINDS, want) then
		return want
	end
	local month, day = Holiday.date(now)
	local at = month * 100 + day
	for _, row in ROWS do
		local from, to = row.from[1] * 100 + row.from[2], row.to[1] * 100 + row.to[2]
		if from <= to and at >= from and at <= to or from > to and (at >= from or at <= to) then
			return row.kind
		end
	end
	return nil
end

-- Какие мелочи карты сегодня праздничные: у стен каждая вторая, у дороги тоже. Своя тема карты остаётся видна.
function Holiday.wall(n: number): boolean
	return n % 2 == 0
end
function Holiday.edge(n: number): boolean
	return n % 2 == 1
end

return Holiday
