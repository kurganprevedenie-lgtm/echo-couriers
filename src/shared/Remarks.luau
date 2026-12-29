-- Что персонаж говорит про твою поездку: похвала, шутка про аварии или слова питомцу. Никогда не ругает.
-- Без Roblox API, тест tests/remarks.luau.
local Remarks = {}

Remarks.clean = { "И ни одной царапины!", "Чисто проехал!", "Вот это водитель!", "Ни разу не задел!" }
Remarks.tricks = { "Видел, как ты проскочил!", "Впритирку! Ух ты!", "Ну ты и ловкач!" }
Remarks.bumps = { "Бампер почти целый!", "Зато весело!", "Машина тоже хочет отдохнуть", "Эхо передаёт привет!" }
Remarks.pet = { "Какой у тебя питомец!", "Можно его погладить?", "Он мне подмигнул!" }

-- trip: аварии и трюки этой доставки, есть ли питомец. turn: номер сцены, чтобы фразы не повторялись подряд.
function Remarks.pick(trip: { crashes: number, tricks: number, pet: boolean }, turn: number): string
	local list
	if trip.pet and turn % 3 == 0 then
		list = Remarks.pet
	elseif trip.crashes >= 2 then
		list = Remarks.bumps
	elseif trip.tricks >= 2 then
		list = Remarks.tricks
	elseif trip.crashes == 0 then
		list = Remarks.clean
	else
		list = Remarks.bumps
	end
	return list[(turn - 1) % #list + 1]
end

return Remarks
