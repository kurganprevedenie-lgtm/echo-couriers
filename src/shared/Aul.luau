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
	{ id = "aul_leila", name = "Лейла", line = "Термокороб для курьера. Старый унёс орёл.", after = "Короб мой! Орлу я оставила записку и бутерброд.", sx = 0, sz = 86, yaw = 0, gx = 38, gz = 79, cx = 3, cz = 70 },
	{ id = "aul_timur", name = "Тимур", line = "Заплатка для колеса. Дорога в горы колючая.", after = "Держит! Теперь только вверх. Вниз оно само.", sx = -86, sz = -65, yaw = -math.pi / 2, gx = 48, gz = -44, cx = 60, cz = -55 },
	{ id = "aul_amina", name = "Амина", line = "Мешок муки. Печь уже нервничает.", after = "Первая лепёшка тебе. Вторая тоже. Я их уже напекла.", sx = -20, sz = 26, yaw = -0.6, gx = -28, gz = 80, cx = 0, cz = 57 },
	{ id = "aul_murad", name = "Мурад", line = "Новый мастерок. Старый замурован в башню.", after = "Хорош! Этот привяжу к поясу. Башен больше не хватит.", sx = -73, sz = -66, yaw = 3.14, gx = -73, gz = 5, cx = -73, cz = -18 },
	{ id = "aul_zara", name = "Бабушка Зара", line = "Очки для сада. Без них абрикосы прячутся.", after = "Вижу! Все сорок два на месте. А ты похудел, ешь.", sx = 43, sz = 84, yaw = 0.32, gx = 67, gz = -55, cx = 79, cz = 24 },
	{ id = "aul_ruslan", name = "Руслан", line = "Гайка для трактора. Одна, зато какая!", after = "Подошла! Трактор завёлся и испугался сам себя.", sx = 85, sz = -58, yaw = 2.2, gx = 13, gz = 10, cx = 49, cz = -59 },
	{ id = "aul_rashid", name = "Дядя Рашид", line = "Чайник для гостей. Гости уже на третьем рассказе.", after = "Успел! Сейчас начнётся четвёртый рассказ. Садись.", sx = -77, sz = 24, yaw = 1.0, gx = -55, gz = -57, cx = -39, cz = -51 },
	{ id = "aul_madina", name = "Мадина", line = "Поварёшка для большого казана. Последняя посылка!", after = "Ужин готов! Зовите всех, казана хватит на две горы.", sx = 35, sz = -52, yaw = 2.1, gx = -16, gz = 13, cx = 0, cz = 10 },
}

return Aul
