-- «Аул над облаками»: стены, башни и маршруты. x и z в studs, центр 0, 0. Формат как в Level.luau.
-- Пять террас над пропастью, между ними мосты и горные дороги. Пропасть закрыта кругами из AulEdge.luau
-- (считает maps/aul/edge.py). Вид карты: src/client/Aul.client.luau.
local Edge = require("./AulEdge")
local Aul = {}

-- Дома. kind и имя нужны только виду.
Aul.houses = {
	{ x = -31, z = 68, w = 20, d = 12, kind = "market" },
	{ x = 20, z = 67, w = 24, d = 13, kind = "bakery" },
	{ x = -55, z = -71, w = 24, d = 13, kind = "guest" },
	{ x = 64, z = -71, w = 27, d = 13, kind = "barn" },
	{ x = 12, z = 23, w = 19, d = 13, kind = "garage" },
	{ x = -12, z = 1, w = 16, d = 10, kind = "home" },
	{ x = -85, z = 5, w = 12, d = 18, kind = "home" },
	{ x = 37, z = -36, w = 10, d = 12, kind = "home" },
}
-- Круглое: сторожевые башни, родник, старое дерево.
Aul.round = {
	{ x = 48, z = 65, t = 5, kind = "tower" },
	{ x = -84, z = -48, t = 5, kind = "tower" },
	{ x = -5, z = 62, t = 3.4, kind = "spring" },
	{ x = -45, z = -45, t = 3, kind = "tree" },
	{ x = 63, z = -48, t = 3, kind = "tree" },
}
Aul.walls = {}
for _, h in Aul.houses do
	table.insert(Aul.walls, { x = h.x, z = h.z, w = h.w, d = h.d })
end
Aul.curves = {}
for _, r in Aul.round do
	table.insert(Aul.curves, { x = r.x, z = r.z, r = 0, t = r.t })
end
for _, r in Edge.rocks do
	table.insert(Aul.curves, r)
end

Aul.routes = {
	{ id = "aul_amina", name = "Амина", line = "Мешок муки. Печь уже нервничает.", after = "Первая лепёшка тебе!", sx = -86, sz = -65, yaw = -math.pi * 3 / 4, gx = -28, gz = 80, cx = -25, cz = -60 },
	{ id = "aul_leila", name = "Лейла", line = "Термокороб для курьера. Старый унёс орёл.", after = "Орлу оставила бутерброд.", sx = -72, sz = -78, yaw = math.pi * 3 / 4, gx = 38, gz = 79, cx = 65, cz = -60 },
	{ id = "aul_ruslan", name = "Руслан", line = "Гайка для трактора. Одна, зато какая!", after = "Завёлся! И сам испугался.", sx = -72, sz = -42, yaw = math.pi * 3 / 4, gx = 13, gz = 10, cx = -40, cz = -50 },
	{ id = "aul_madina", name = "Мадина", line = "Поварёшка для большого казана.", after = "Зовите всех, казана хватит!", sx = -36, sz = -72, yaw = math.pi, gx = -16, gz = 13, cx = 20, cz = -55 },
	{ id = "aul_zara", name = "Бабушка Зара", line = "Очки для сада. Без них абрикосы прячутся.", after = "Вижу! А ты похудел, ешь.", sx = 0, sz = 86, yaw = math.pi / 4, gx = 67, gz = -55, cx = 85, cz = -75 },
	{ id = "aul_murad", name = "Мурад", line = "Новый мастерок. Старый замурован в башню.", after = "Этот привяжу к поясу.", sx = 36, sz = -66, yaw = math.pi / 2, gx = -73, gz = 5, cx = -80, cz = 30 },
	{ id = "aul_timur", name = "Тимур", line = "Заплатка для колеса. Дорога в горы колючая.", after = "Держит! Теперь только вверх.", sx = 54, sz = 84, yaw = 0, gx = 48, gz = -44, cx = 30, cz = -70 },
	{ id = "aul_rashid", name = "Дядя Рашид", line = "Чайник для гостей. Гости уже на третьем рассказе.", after = "Садись, сейчас расскажу.", sx = 85, sz = -58, yaw = math.pi / 2, gx = -55, gz = -57, cx = -90, cz = -55 },
	{ id = "aul_leila", name = "Лейла", line = "Записка от орла. С жирными пятнами.", after = "Просит ещё бутерброд!", sx = 84, sz = -72, yaw = math.pi, gx = -42, gz = 49, cx = 45, cz = 55 },
	{ id = "aul_amina", name = "Амина", line = "Сыр для орла. Горный, с дырками.", after = "Одну дырку он уже съел.", sx = 66, sz = 42, yaw = -math.pi / 4, gx = 18, gz = -60, cx = 55, cz = 70 },
	{ id = "aul_ruslan", name = "Руслан", line = "Очки пилота. Орёл учит летать трактор.", after = "Взлетел! На целый метр.", sx = -54, sz = 72, yaw = -math.pi / 4, gx = 84, gz = 30, cx = 25, cz = 20 },
	{ id = "aul_madina", name = "Мадина", line = "Большое блюдо. Орёл приведёт всю стаю.", after = "Садитесь! Крылья помыли?", sx = 24, sz = 90, yaw = math.pi / 4, gx = -81, gz = -24, cx = -50, cz = -40 },
}

return Aul
