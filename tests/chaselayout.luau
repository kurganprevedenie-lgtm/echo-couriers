-- Экран «Облавы»: на любых телефонах и мониторах карточки не налезают и не уходят за край. Запуск: luau tests/chaselayout.luau
local Layout = require("../src/shared/ChaseLayout")
local Shots = require("../src/shared/ChaseShots")
local SCREENS = { { 568, 320 }, { 640, 360 }, { 667, 375 }, { 812, 375 }, { 844, 390 }, { 932, 430 }, { 360, 640 }, { 375, 667 }, { 390, 844 }, { 430, 932 }, { 768, 1024 }, { 1024, 768 }, { 1280, 720 }, { 1366, 768 }, { 1920, 1080 }, { 3440, 1440 } }
local checked = 0
for _, screen in SCREENS do
	local W, H = screen[1], screen[2]
	for _, state in { "ready", "count", "drive", "over" } do
		for _, touch in { false, true } do
			local list = {}
			for name, b in Layout.boxes(W, H, touch, state) do
				-- Цифра отсчёта крупная, но рамка у неё с запасом. Показывается только на отсчёте, рывок только в езде.
				if not (name == "Count" and state ~= "count") and not (name == "Dash" and state ~= "drive") then
					table.insert(list, { name = name, x = b.x, y = b.y, r = b.x + b.w * b.scale, d = b.y + b.h * b.scale })
				end
			end
			for i, a in list do
				local where = `{W}x{H} {state}: {a.name}`
				assert(a.x >= -0.5 and a.y >= 0 and a.r <= W + 0.5 and a.d <= H + 0.5, `{where} за краем`)
				for j = i + 1, #list do
					local b = list[j]
					local across = math.min(a.r, b.r) - math.max(a.x, b.x)
					local down = math.min(a.d, b.d) - math.max(a.y, b.y)
					-- Сообщение живёт пару секунд и рамка у него с запасом на три строки.
					local loose = a.name == "Message" or b.name == "Message" or a.name == "Count" or b.name == "Count"
					if not (loose and state ~= "ready") then
						assert(across <= 1 or down <= 1, `{where} налезает на {b.name}`)
					end
					checked += 1
				end
			end
		end
	end
	-- Водитель в конце раунда виден рядом с карточкой, и дом его не закрывает.
	local right, up = Layout.driver(W, H)
	local card = Layout.boxes(W, H, false, "over").Result
	local x, z = Shots.aside(right, up, H)
	local stud = 42 / H
	local sx, sy = W / 2 - x / stud, H / 2 - z / stud / 1.3
	assert(sx > card.x + card.w * card.scale + 15 or sy < card.y - 15, `{W}x{H}: карточка закрывает водителя`)
	for n = 0, 400 do
		local eye = Shots.over(n * 0.1, false)
		local reach = math.max(math.abs(eye[1] + x), math.abs(eye[3] + z))
		assert(3 + (eye[2] - 3) * 8 / reach > 9, `{W}x{H}: дом закрывает водителя`)
	end
end
print("OK: экранов", #SCREENS, "пар", checked)
