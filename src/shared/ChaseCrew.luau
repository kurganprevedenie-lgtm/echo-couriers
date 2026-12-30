-- Кто едет в «Облаве» (klarik9107): робот или житель одной из карт. Скорость у всех одна, иначе от дронов не уйти,
-- зато у каждого своя польза. Без Roblox API, тест tests/chasecrew.luau.
export type Driver = {
	id: string, -- имя файла в Characters, "" значит робот
	name: string,
	about: string, -- чем полезен
	dash: number?, -- на сколько секунд раньше готов рывок
	strong: boolean?, -- тяжёлая посылка весит как обычная
	gentle: boolean?, -- хрупкие не трескаются
	urgent: number?, -- лишние секунды для срочной
	bush: number?, -- с какого расстояния дрон ещё видит в кустах, обычно 14
	pocket: string?, -- предмет в кармане на старте
	shield: number?, -- щит на старте, секунды
	near: number?, -- во сколько раз дороже «На волоске»
	streak: number?, -- лишние секунды серии
	boost: number?, -- во сколько раз дольше хорошие предметы
}

local Crew = { BUSH = 14 }

Crew.list = {
	{ id = "", name = "Робот-курьер", about = "Рывок готов быстрее", dash = 0.6 },
	{ id = "gaika", name = "Тётя Гайка", about = "Тяжёлые посылки не тормозят", strong = true },
	{ id = "gena", name = "Таксист Гена", about = "Срочные ждут на 15 секунд дольше", urgent = 15 },
	{ id = "plie", name = "Балерина Плие", about = "Хрупкие посылки не трескаются", gentle = true },
	{ id = "zhuzha", name = "Пчела Жужа", about = "«На волоске» втрое дороже", near = 3 },
	{ id = "krot", name = "Крот Фонарёв", about = "В кустах почти не видно", bush = 7 },
	{ id = "klesh", name = "Клёш-8", about = "Начинает с приманкой в кармане", pocket = "decoy" },
	{ id = "village_rooster", name = "Курьер Петя", about = "Хорошие предметы действуют дольше", boost = 1.3 },
	{ id = "kit_baty", name = "Усач", about = "Серия ждёт на 10 секунд дольше", streak = 10 },
	{ id = "attic_tim", name = "Щелкунчик Тим", about = "Первую минуту едет со щитом", shield = 60 },
} :: { Driver }

-- Следующий по кругу: side 1 вправо, -1 влево.
function Crew.turn(n: number, side: number): number
	return (n - 1 + side) % #Crew.list + 1
end

return Crew
