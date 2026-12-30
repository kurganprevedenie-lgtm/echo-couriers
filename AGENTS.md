# Эхо-Курьеры: общий контекст для всех нейросетей

Прочитай этот файл и `TASKS.md` перед работой. Отвечай пользователю по-русски и просто: команда только учится.

## Игра
Оригинальная игра для Roblox. Роботы-курьеры развозят посылки по космической станции «Док 7». Каждая завершённая поездка записывается и становится **эхом**: в следующей поездке прошлые роботы едут рядом и мешают. Заряд батареи общий на всю смену: тратится со временем и при ударах об эхо, пополняется кружками с секундами на полу. После каждой доставки идёт короткая сцена с персонажем.

Механика вдохновлена играми с повтором собственных поездок. Название, мир, персонажи, тексты, карты, модели и музыка у нас только свои. Ничего не копируй из *Does not Commute* и других игр.

## Команда: три роли
1. **Геймплей и уровни** (`kurganprevedenie-lgtm`): `src/client/Main.client.luau`, `src/shared/Recording.luau`, `src/shared/Driving.luau`, `src/shared/Config.luau`, `src/shared/Level.luau`, `tests/`
2. **Текстуры и графика** (`klarik9107`): `src/shared/Theme.luau`, персонажи сцен в `src/shared/Characters/` (инструкция в `README.md` этой папки), текстуры, модели, свет и эффекты
3. **Интерфейс, звук, история** (`WhoisGregory`): `src/client/Ui.luau`, новые файлы `src/client/Ui*.luau`, `src/client/Sound*.luau`, тексты роботов (сейчас лежат в `Level.luau`, менять по договорённости с геймплеем)

Общие файлы: `src/client/Main.client.luau`, `src/shared/Config.luau`, `default.project.json`. Их меняет один человек за раз, предупредив остальных в чате.

Чужие файлы меняй только после договорённости с их владельцем. Кто какую роль взял, записано в `TASKS.md`.

## Правила работы
- Источник правды для кода: GitHub. Скрипты правим в папке `src`, а не в Studio.
- Перед задачей: `git switch main`, `git pull`, затем новая ветка `git switch -c имя/задача`.
- Одна ветка, одна небольшая задача. Готово: commit, push, Pull Request. Прямо в `main` не пушим, `push --force` не делаем: GitHub это запрещает.
- Перед Pull Request объедини свежую `main` со своей веткой. Объединить Pull Request можно, только когда проверка `check` зелёная.
- При конфликте не выбрасывай чужие изменения. Объясни конфликт и спроси.
- Commit, push и установку программ делай только с согласия своего пользователя.
- Не добавляй в проект пароли, токены и cookie `.ROBLOSECURITY`.
- Не вставляй непроверенные модели и скрипты из Toolbox.

## Проверка
- `luau tests/logic.luau`: логика и проходимость маршрутов (если установлен Luau)
- `rojo build -o game.rbxl`: сборка
- Затем открыть `game.rbxl` в Studio и нажать Play. Не говори, что игра проверена, если Play не запускали.

## Устройство
- Язык Luau, код попадает в Studio через Rojo 7.8.1 (`default.project.json`).
- `Recording` и `Level` не используют Roblox API, чтобы тесты работали без Studio.
- «Чердак после полуночи» (`src/shared/Attic.luau`, вид `src/client/Attic.client.luau`): поезд ходит по кольцу, ждёт роботов у переезда и никого не сбивает. Детали собирает `maps/attic/convert.py`, данные руками не менять.
- Езда считается у игрока на клиенте. Одиночная смена сервер не трогает.
- Гонка до 4 игроков: правила в `src/shared/RaceRules.luau` (без Roblox API, тест `tests/race.luau`), сервер `src/server/Race.server.luau`, у игрока `src/client/Race.luau`, надписи в `src/client/UiRace.luau`. Старт, порядок доставок и места решает сервер. Соперники не твёрдые.
- Сцена с персонажем: `src/client/Cutscene.luau`, танец и звуки каждого персонажа в `src/client/Dances.luau`, салют в `src/client/Fireworks.luau`. У остальных карт свои танцы (`GardenDances.luau`, `MoscowDances.luau`, `AbyssDances.luau`, `VillageDances.luau`, `AtticDances.luau`) и своё место сцены (`GardenStage.luau`, `MoscowStage.luau`, `AbyssStage.luau`). Настоящие звуки в `src/client/SoundFx.luau`, номера брать только у Roblox и ProSoundEffects.
- «Садовый квартал» круглый: кольца изгороди, круглые дома и маршруты в `src/shared/Garden.luau`, вид по этим же числам строит `src/client/Garden.client.luau`. Круглые стены есть только у него (`curves` и `rim`, расчёт в `Level.nearCurve`), у остальных карт стены прямоугольные. Старая квадратная карта из Blender лежит в `maps/garden`, в игре её больше нет.
- У каждого персонажа своя езда (скорость, разгон, поворот, рост): `src/shared/Riders.luau`. Большие медленнее, маленькие быстрее. Новый персонаж обязан там быть, иначе тест не пройдёт.
- Лица в сценах: когда моргнуть, глянуть вбок и открыть рот, решает `src/shared/Face.luau` (тест `tests/face.luau`), глаза и рот на модели находит `src/client/FaceRig.luau` по имени `Eye_Neon` или атрибуту `Eye`. Места сцены `KitchenStage.luau` и `DockStage.luau` строятся набором `StageKit.luau`.
- Содержимое посылок: `src/shared/CargoModel.luau`, у каждого персонажа своё (проверяет `python3 tests/cargo.py`). В сцене коробка открывается сбоку от персонажа.
- Тряску камеры и вспышки игрок выключает в «Как играть»: атрибут игрока `Calm`, поле `calm` в сохранении. Новая тряска обязана его проверять.
- Между уровнями сцена `src/client/Travel.luau`: все персонажи пройденной карты садятся в свой транспорт и едут на следующую.
- Карты по порядку: «Док 7», «Москва» (`src/shared/Moscow.luau`, вид в `src/client/Moscow.client.luau`), «Садовый квартал», «Abyss 8» (`src/shared/Abyss.luau`, вид в `src/client/Abyss.client.luau`; детали карты и персонажей собирает `maps/abyss8/convert.py` из файла Studio). Свет каждой карты задаётся через `src/client/MapLight.luau`, там же дымка вдали (таблица `SKY`), меняется плавно. Живые мелочи карт (корабли, рыбы, куры, снег): `src/client/MapLife.client.luau`, новой карте своя функция в `LIFE`. На слабом телефоне мелочей двигается меньше: решает `src/shared/Pace.luau` (тест `tests/pace.luau`). Там же `src/client/MapTrim.luau` прячет у карты мелкие детали и тени, папку новой карты впиши в `MAPS`. Выбор в меню «Уровни», после пройденной смены кнопка «Следующий уровень» (`UiNext.luau`). Карту меняет `buildLevel` в `Main.client.luau`: атрибут `Level` у мира говорит остальным скриптам перестроиться. Гонка идёт на любой карте: её выбирают голосами, голос игрока это карта, где он нажал «Гонка» (`RaceRules.pickMap`). Монеты за места: `RaceRules.coins`, выдаёт `Pets.server.luau` через `src/server/Rewards.luau`. Тесты проверяют все карты из `Level.ids`.
- Фоновая музыка: `src/client/Music.client.luau`, у меню, каждой карты и «Облавы» по две мелодии. Номера только из лицензированной библиотеки Roblox (автор APMOfficial). Новой карте добавь свои.
- Новичок (меньше трёх доставок, сундуков не открывал) сразу едет без меню. Что подсказать, решает `src/shared/Lesson.luau` (тест `tests/lesson.luau`), рисуют `UiHint.luau` и `UiInvite.luau`. В его первой поездке батарея не тратится. В Studio без сохранений новичок выключен, включить для проверки: `Config.TestNewcomer`.
- Окна с моделями (сундуки, машины, магазин, уровни, знакомые) собирают картинки по одной за кадр, иначе телефон дёргается. В `UiPets.luau` новую модель добавляй через `soon`.
- Сколько играть до первой машины и полной коллекции, проверяет `tests/economy.luau`. Меняешь цены, шансы или награды: запусти его.
- Батарея села в гонке: игрок может сразу ехать дальше один (`Race.exit`), монеты за довезённое сервер даёт в конце гонки.
- Геймпад: `src/client/Pad.luau`, правила `src/shared/PadRules.luau` (тест `tests/pad.luau`). Новое большое окно впиши в `PadRules.WINDOWS`, окна покупок за Robux туда не вписывать: сама собой покупка не выбирается. «Облава» с геймпада пока не управляется.
- Надписи, которые обновляются каждый кадр, ставь через `src/client/SetText.luau`.
- Трюк «Впритирку» и серии: `src/shared/Tricks.luau` (тест `tests/tricks.luau`), надпись `UiTricks.luau`, потолок монет на сервере в `PetRules.trickCoins`. Смешная авария (шапки, гайки, звёзды, ворчание эха): `src/client/Silly.luau`.
- Число поездок, размер и заряд у каждой карты свои: `Level.routesOf`, `Level.sizeOf`, `Level.batteryOf` (поля `size` и `battery` в таблице `maps`, по умолчанию 204 и `Config.Battery`). Число 8 в коде не писать (тест `tests/bigmap.luau`).
- Парад эхо после последней доставки (все поездки разом и быстро, состояние `parade` в Main): `src/shared/Parade.luau` (тест `tests/parade.luau`), надписи `UiParade.luau`. В гонке его нет.
- Фоторежим парада (состояние `photo` в Main): позы, рамки и камера в `src/shared/Photo.luau` (тест `tests/photo.luau`), кнопки и снимок `src/client/UiPhoto.luau`. Сохраняет картинку сам Roblox и спрашивает игрока.
- Лучшая смена друга едет рядом (розовая прозрачная машина, врезаться нельзя): запись и её проверка `src/shared/Tape.luau` (тест `tests/tape.luau`), вид `src/client/FriendGhost.luau`. Сервер держит записи в памяти, пока игрок здесь (`actions.tape`), и показывает их атрибутом игрока `Tape_карта`. Наград за это нет.
- Звёзды и рекорды за смену: `src/shared/Stars.luau` (тест `tests/stars.luau`, время на третью звезду в `Stars.PAR`, новой карте нужна своя строка). Лежат в том же сохранении `Pets_v1`, поле `maps`. Сервер проверяет отчёт о поездке (`Stars.honest`). Итог на экране: `UiStars.luau`.
- Доставку сервер отбрасывает, только если она быстрее возможного (`Stars.gap`, `Stars.FASTEST`): новое ускорение проверяй в `tests/stars.luau`, иначе пропадут монеты и звёзды. Кнопка «В меню»: `toMenu` в `Main.client.luau`, состояние `menu`
- Задания дня: `src/shared/Quests.luau` (тест `tests/quests.luau`), у всех игроков одинаковые, награду сервер выдаёт сам через `PetRules.quest`. Вкладка «Задания» и плашка в `UiPets.luau`.
- Питомец в поездке моргает (`PetModel.shut`), радуется доставке, пугается удара и засыпает на стоянке: `PetFollow.client.luau`. Слова персонажа о поездке: `src/shared/Remarks.luau` (тест `tests/remarks.luau`).
- «Смена дня»: `src/shared/Twist.luau` (тест `tests/twist.luau`), первая карточка в «Уровнях». Каждый день карта из задания дня и забавное правило, у всех одинаково. Правило лежит в `Level.twist` (его ставит Main, сбрасывает `Level.select`), действует в `Driving` и в местах эхо (`Twist.sample`, `Twist.height`). Рекорд и награда в сохранении `Pets_v1`, поле `twist`, звёзды карты не трогает. Новое правило проверить водителем: `luau tests/logic.luau -a карта правило`.
- Спрятанные открытки: `src/shared/Postcards.luau` (тест `tests/postcards.luau`), по три на карте, история первого курьера. Вид и листок `src/client/PostcardView.luau`, находку записывает сервер (поле `cards` в `Pets_v1`). Прочитать снова можно в «Знакомых». Новой карте нужны три места и три строки.
- Дружба: ступени в `Friends.STEPS`, слова в `Remarks.grew`, сердечки и наклейка в `UiFriends.luau`.
- «Общая посылка»: `src/shared/BigParcel.luau` (тест `tests/bigparcel.luau`), доставки всех игроков сервера, считает `Pets.server.luau`, праздник `src/client/Party.luau`.
- Танцы машины после доставки: `src/shared/Cheers.luau` (тест `tests/cheers.luau`), выбираются сами по персонажу или скину.
- Награда за всех 10 питомцев карты (след и знак у имени): `src/shared/Collections.luau` (тест `tests/collections.luau`). Знак виден в списке игроков и над машиной в гонке. Эти следы не продаются.
- Скины машин: список и цены `src/shared/Skins.luau` (тест `tests/skins.luau`), модели из деталей `SkinModel.luau`, на дороге их показывает `src/client/SkinFollow.client.luau`. Персонаж стоит на машине: высота в атрибуте `Seat` у робота. Скин не меняет скорость и размер для ударов. Без скина персонаж едет на обычной тележке (`cart` в `SkinModel.luau`), робот-курьер на своих колёсах, у эха простая тележка `SkinModel.ghost`.
- Гараж курьера (кнопка вверху вкладки «Машины»): что видно и где стоит `src/shared/Garage.luau` (тест `tests/garage.luau`), комната `src/client/UiGarage.luau`. К другим игрокам сервера можно заглянуть (`actions.garage`) и поставить сердечко (`actions.like`). Монеты и покупки чужим не показываем.
- Крен, колёса, занос и настроение машины: `src/shared/CarMotion.luau` (тест `tests/motion.luau`). Тень, пыль, следы шин, полосы рывка, искры: `src/client/CarLook.luau`; новой карте добавь туда строку в `DUST`. Удары и трюки Main пишет в атрибуты робота `Crashes` и `Tricks`.
- Сезонный путь: `src/shared/Season.luau` (тест `tests/season.luau`), 30 ступеней, награды сервер выдаёт сам. Новый сезон: поменять `ID`, имя и награды, добавить товар с `season = ID`. На золотой дорожке нельзя давать монеты, спины и ключи.
- Витрина и примерка: `UiPets.showcase` показывает товар крупно, `UiPets.try` даёт одну поездку на чужой вещи через местные атрибуты `TrySkin`, `TryPets`, `TryTrail` (сервер о них не знает). Наборы недели: поле `week` в `Shop.luau`, по кругу.
- Меню: живой фон `src/client/MenuScene.luau`, карточки уровней в `UiMenu.luau` (таблица `LEVELS`: небо, земля и главный питомец карты). Заставка загрузки `src/first/Loading.client.luau` работает раньше игры, оба языка держит у себя, уходит по атрибуту `MenuReady`. Нажатие всех кнопок оживляет `Buttons.client.luau`.
- Английский язык: код пишет по-русски, `src/client/Localize.client.luau` переводит всё, что появляется на экране, если Roblox игрока не на русском. Любой новой надписи нужна строка в `src/shared/LangEn.luau`, иначе проверка `python3 tests/lang.py` не пройдёт. Числа и имена в шаблоне пишем как `{}`.
- Старт игры: мир `EchoCouriersWorld` создаёт `Main.client.luau` уже после подключения файлов. Файл, который Main подключает через `require`, не должен ждать мир при загрузке, иначе игра навсегда останется на заставке. Проверяет `python3 tests/startup.py`.
- Окно (`ScreenGui`), где меняют `ZIndex`, обязано иметь `ZIndexBehavior = Sibling`, иначе рамка закроет свой текст. Проверяет `python3 tests/layers.py`.
- В Studio игра всегда на русском. Посмотреть английский: `Config.TestEnglish = true`, потом вернуть false.
- Статистика: ступени новичка `src/shared/Funnel.luau` (тест `tests/funnel.luau`, номера не менять), отправка в Roblox Analytics `src/server/Stats.luau`. Личных данных там быть не должно.
- Точка доставки и стрелка к ней: `src/client/Checkpoint.luau`. Дверь по теме карты, получатель, полёт посылки и конфетти: `src/client/Doorstep.luau`, места для них выбирает `src/shared/Doorstep.luau` (тест `tests/doorstep.luau`); новой карте нужны своя дверь в `DoorModel.luau` и строка в `CONFETTI`. Чек с монетами: `UiReceipt.luau`, число приходит с сервера.
- Продолжение проигранного раунда за Robux: `src/server/Continue.server.luau` и `src/client/Continue.luau`. Номер товара в `Config.ContinueProduct`; пока там 0, кнопка есть только в Studio и бесплатна. В гонке продолжения нет.
- Питомцы: список, сундуки и шансы в `src/shared/Pets.luau`, правила (монеты, спины, ключи, гарантия) в `PetRules.luau`, модели в `PetModel.luau` и `ChestModel.luau`, движения в `PetMoves.luau`. Тест `tests/pets.luau`. Сохранение и выдача только на сервере: `src/server/Pets.server.luau`. У игрока: `PetData.luau` (связь), `UiPets.luau` (окно: сундуки, коллекция, магазин), `PetRoom.luau` (появление, у легендарных концовки `FINALES`), `PetSounds.luau`, `PetDecor.luau` (комната сундука у каждой карты), `PetFinales.luau` (концовки эпических: новому эпическому питомцу нужна своя), `PetFollow.client.luau` (питомец и след рядом с машиной). Новому питомцу нужны строка в `Pets.luau`, модель и голос.
- «Ледяной порт» (`src/shared/IcePort.luau`, вид `src/client/IcePort.client.luau`, персонажи `src/shared/PortCharacter.luau`, танцы `PortDances.luau`, сцена `PortStage.luau`, тест `tests/iceport.luau`): больше остальных в 1,3 раза, на льду заносит (`Config.IceGrip`), ледокол закрывает проход по расписанию. Его твёрдую стену двигает `Level.tick`, картинка едет за `Level.moving`.
- «Остров Вулкан» (`src/shared/Volcano.luau`, вид `src/client/Volcano.client.luau`, персонажи `VolcanoCharacter.luau`, танцы `VolcanoDances.luau`, сцена `VolcanoStage.luau`, тест `tests/volcano.luau`): 9 поездок, в 1,5 раза больше. Лава в трёх бродах поднимается по расписанию (`Volcano.moving`), гейзеры подбрасывают (`Level.lift`) и разгоняют (`Config.GeyserPush`). Набор деталей персонажей порта и вулкана общий: `CharacterKit.luau`.
- «Птичий аэропорт» (`src/shared/Airport.luau`, вид `src/client/Airport.client.luau`, персонажи `AirportCharacter.luau`, танцы `AirportDances.luau`, сцена `AirportStage.luau`, тест `tests/airport.luau`): 10 поездок, в 1,9 раза больше. Багажные ленты везут машину, поворотные круги крутят (`Level.carry`), самолёты разбегаются по расписанию (`Airport.plane`), огни у полосы краснеют за две секунды до них (`Airport.warning`).
- «Луна-парк на Луне» (`src/shared/Lunapark.luau`, вид `src/client/Lunapark.client.luau`, персонажи `LunaCharacter.luau`, танцы `LunaDances.luau`, сцена `LunaStage.luau`, тест `tests/lunapark.luau`): последняя карта, 12 поездок, в 2 раза больше. Над упругими кратерами машина летит по инерции (`Level.floating`, высота `Lunapark.lift` зависит только от места), эхо там не мешает. Поезд ходит по кольцу по расписанию (`Lunapark.moving`), ещё каток, дорожки и карусели.
- Новой карте в `Level.ids` нужны ещё: 10 питомцев и сундук (`Pets.luau`, `PetModel.luau`, `ChestModel.luau`, `PetSounds.luau`, концовка в `PetRoom.luau`), набор в `Collections.luau`, цвета и имя следа в `Shop.luau`, транспорт и дорога в `Travel.luau`, время в `Stars.PAR`, мелодии в `Music.client.luau`, перевод в `LangEn.luau`.
- Боссы в конце смены: правила битвы `src/shared/BossRules.luau` (тест `tests/boss.luau`, водитель бьётся с каждым боссом), список, слова и атаки `BossList.luau`, модели в `src/shared/Bosses/` из набора `BossKit.luau` (суставы, броня), показ `src/client/BossMode.luau`, появления `BossEntry.luau`, снаряды `BossFx.luau` и `BossShots.luau`, экран `BossHud.luau`. У каждого босса свой способ победы: правила `src/shared/BossWays.luau`, предметы (ящик, вентиль, шляпы) рисует `BossThings.luau`, слова и звуки в `NOTES`. Место битвы для карты считается само. Новой карте нужны строка в `BossList` (поле `how`: как победить), механика в `BossWays`, модель, появление и снаряд. Включает битву правка `docs/fixes/bosses.patch`.
- Товары за Robux: `src/shared/Shop.luau`. `id = 0`: в Studio покупка пробная и бесплатная, в игре карточка скрыта. Все покупки идут через `src/server/Purchases.luau`, второй `ProcessReceipt` не заводить. Шансы в сундуках обязаны быть видны до открытия, монеты за Robux не продаём: этого требуют правила Roblox о платных случайных предметах и наша схема бесплатных спинов.
- Проверить гонку одному: в Studio режим Server & Clients, 2 игрока.
- Рекорды и награды, если появятся, обязан проверять сервер.
