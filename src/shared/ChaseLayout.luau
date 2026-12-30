-- Где на экране стоят карточки и кнопки «Облавы» (klarik9107). Без Roblox API, тест tests/chaselayout.luau.
-- Считаем в точках экрана от левого верхнего угла, чтобы на любом телефоне ничего не налезало друг на друга.
local Layout = {}

export type Box = { x: number, y: number, w: number, h: number, scale: number, text: number? }

Layout.TOP = 58 -- выше кнопки самого Roblox
Layout.RESULT = 344 -- высота карточки итога

function Layout.boxes(W: number, H: number, touch: boolean, state: string): { [string]: Box }
	local small = W < 520 or H < 520
	local s = if small then 0.8 else 1
	local top = Layout.TOP
	local out: { [string]: Box } = {}
	local function put(name: string, x: number, y: number, w: number, h: number, scale: number?, text: number?)
		out[name] = { x = x, y = y, w = w, h = h, scale = scale or 1, text = text }
	end
	local function middle(name: string, y: number, w: number, h: number, scale: number?, text: number?)
		put(name, W / 2 - w * (scale or 1) / 2, y, w, h, scale, text)
	end

	local mapSize = 180 * (if small then 0.72 else 1)
	local mapLeft, mapTop = W - 12 - mapSize, H - 12 - mapSize
	local leaveLeft = W - 12 - 110 * s
	local pauseLeft = leaveLeft - 8 - 44 * s
	put("Leave", leaveLeft, top, 110, 38, s)
	if state ~= "ready" and state ~= "over" then
		put("Pause", pauseLeft, top, 44, 38, s)
	end

	if state == "over" then
		local w = math.min(400, W * 0.9)
		if W > H then -- карточка слева, водитель справа от неё
			local k = math.min(s, (H - 24) / Layout.RESULT)
			put("Result", math.max(12, W * 0.05), (H - Layout.RESULT * k) / 2, w, Layout.RESULT, k)
		else -- карточка внизу, водитель над ней
			local y = mapTop - 12 - Layout.RESULT * s
			if y < 270 then -- короткий экран: карта уступает место
				middle("Result", H - 12 - Layout.RESULT * s, w, Layout.RESULT, s)
				return out
			end
			middle("Result", y, w, Layout.RESULT, s)
		end
		put("Map", mapLeft, mapTop, 180, 180, mapSize / 180)
		return out
	end

	-- Строка с посылками стоит между очками и паузой. Если узко, уходит ниже.
	local free = 2 * math.min(W / 2 - (22 + 190 * s), pauseLeft - 10 - W / 2)
	local own = free < (if W > H then 200 else 260)
	local statusScale = math.min(1, (if own then W - 24 else free) / 430)
	local y = if own then top + 74 * s + 8 else top
	middle("Status", y, 430, 32, statusScale)
	y += 32 * statusScale + 5

	local words = if small then 18 else 26
	if small and state == "ready" then -- до старта считать нечего, место нужно выбору
		out["Status"] = nil :: any
		y = top - 6
	else
		put("Score", 12, top, 190, 74, s)
	end
	if state == "ready" then
		local wide = if small then 2 * (leaveLeft - 8 - W / 2) else W * 0.92
		if W < H or not small then -- под очками и кнопкой «В меню», во всю ширину
			y, wide = math.max(y, if small then top + 42 else top + 78), W * 0.92
		end
		middle("Message", y + 6, wide, words * (if W < H then 4.6 else 5.5), 1, words)
		local bottom = if small then 12 else 24
		local width = math.min(600, W * 0.94)
		middle("Levels", H - bottom - 84, width, 84)
		middle("Crew", H - bottom - 84 - 8 - 54, math.min(420, W * 0.94), 54)
		if W / 2 + width / 2 + 8 < mapLeft then
			put("Map", mapLeft, mapTop, 180, 180, mapSize / 180)
		end
		return out
	end

	middle("Alarm", y, 190, 8, s)
	y += 8 * s + 7
	middle("Slots", y, 190, 34, s)
	y += 34 * s + 5
	if own then
		put("Event", 12, y, 190, 30, s)
		y += 30 * s + 5
	else
		put("Event", 12, top + 74 * s + 6, 190, 30, s)
	end
	-- Действующие предметы: не шире места между карточками слева и кнопками справа.
	middle("Active", y, if own then W - 24 else W - 2 * (22 + 190 * s), if small then 34 else 40, 1, if small then 13 else 16)
	y += if small then 36 else 42
	middle("Message", y, W * 0.86, words * 3.5, 1, words)
	middle("Count", H * (if small then 0.64 else 0.55) - 100 * s, 200, 200, s)

	put("Map", mapLeft, mapTop, 180, 180, mapSize / 180)
	put("Pocket", 12, H - 20 - 54 * s, 190, 54, s)
	local press = if touch then 1.2 else 1
	local dashTop = H - 20 - 54 * press
	if W / 2 + 65 * press + 8 > mapLeft or W / 2 - 65 * press - 8 < 12 + 190 * s then
		dashTop = mapTop - 12 - 54 * press -- узкий экран: над картой и карманом
	end
	middle("Dash", dashTop, 130, 54, press)
	return out
end

-- На сколько точек сдвинуть водителя от середины экрана в конце раунда, чтобы карточка его не закрывала: вправо и вверх.
function Layout.driver(W: number, H: number): (number, number)
	local boxes = Layout.boxes(W, H, false, "over")
	local card = boxes.Result
	if W > H then
		return (card.x + card.w * card.scale + boxes.Map.x) / 2 - W / 2, 0
	end
	return 0, H / 2 - (Layout.TOP + 40 + card.y) / 2
end

return Layout
