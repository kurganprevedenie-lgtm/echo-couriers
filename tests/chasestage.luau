-- Камера «Облавы» на старте и в конце: водителя не закрывают дома. Запуск: luau tests/chasestage.luau
-- Дом высотой 9 начинается в 8 studs от середины улицы. Луч от камеры к водителю должен пройти над ним.
local file = require("../src/shared/ChaseShots")
for _, calm in { false, true } do
	for n = 0, 400 do
		local eye = file.over(n * 0.1, calm)
		-- Где луч к груди водителя (высота 3) пересекает край дома.
		local reach = math.max(math.abs(eye[1]), math.abs(eye[3]))
		local height = 3 + (eye[2] - 3) * 8 / reach
		assert(height > 9, `на {n * 0.1} с дом закрывает водителя: луч на высоте {height}`)
		local near = file.ready(n * 0.1, calm)
		assert(near[2] > 6 and math.sqrt(near[1] ^ 2 + near[3] ^ 2) < 24, "на старте камера должна быть близко")
	end
end
assert(file.over(0, true)[1] == file.over(9, true)[1], "в спокойном режиме камера стоит")
print("OK: камера")
