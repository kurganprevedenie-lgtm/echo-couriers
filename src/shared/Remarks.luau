-- Что персонаж говорит про твою поездку: похвала, шутка про аварии или слова питомцу. Никогда не ругает.
-- Без Roblox API, тест tests/remarks.luau.
local Remarks = {}

Remarks.clean = { "И ни одной царапины!", "Чисто проехал!", "Вот это водитель!", "Ни разу не задел!" }
Remarks.tricks = { "Видел, как ты проскочил!", "Впритирку! Ух ты!", "Ну ты и ловкач!" }
Remarks.bumps = { "Бампер почти целый!", "Зато весело!", "Машина тоже хочет отдохнуть", "Эхо передаёт привет!" }
Remarks.pet = { "Какой у тебя питомец!", "Можно его погладить?", "Он мне подмигнул!" }
-- Дружба выросла: приятель, друг, лучший друг (Friends.luau). Потом старый друг иногда радуется встрече.
Remarks.grew = { [2] = { "О, это снова ты! Рад!", "Я тебя запомнил!" }, [3] = { "Мы теперь друзья!", "Привёз друг, вот удача!" }, [4] = { "Лучший друг! Вот наклейка!" } }
Remarks.old = { "Лучший курьер на свете!", "Я ждал именно тебя!", "Друг приехал! Ура!" }

-- trip: аварии и трюки этой доставки, есть ли питомец, friend: уровень дружбы, grew: вырос прямо сейчас. turn: номер сцены, чтобы фразы не повторялись подряд.
function Remarks.pick(trip: { crashes: number, tricks: number, pet: boolean, friend: number?, grew: boolean? }, turn: number): string
	local list
	local friend = trip.friend or 0
	if trip.grew and Remarks.grew[friend] then
		list = Remarks.grew[friend]
	elseif friend >= 4 and turn % 2 == 0 then
		list = Remarks.old
	elseif trip.pet and turn % 3 == 0 then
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
