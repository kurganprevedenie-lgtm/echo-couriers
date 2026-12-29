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
- Езда считается у игрока на клиенте. Одиночная смена сервер не трогает.
- Гонка до 4 игроков: правила в `src/shared/RaceRules.luau` (без Roblox API, тест `tests/race.luau`), сервер `src/server/Race.server.luau`, у игрока `src/client/Race.luau`, надписи в `src/client/UiRace.luau`. Старт, порядок доставок и места решает сервер. Соперники не твёрдые.
- Сцена с персонажем: `src/client/Cutscene.luau`, танец и звуки каждого персонажа в `src/client/Dances.luau`, салют в `src/client/Fireworks.luau`. У остальных карт свои танцы (`GardenDances.luau`, `MoscowDances.luau`, `AbyssDances.luau`) и своё место сцены (`GardenStage.luau`, `MoscowStage.luau`, `AbyssStage.luau`). Настоящие звуки в `src/client/SoundFx.luau`, номера брать только у Roblox и ProSoundEffects.
- Новые карты собираются кодом в Blender (`bpy`): `maps/garden/build.py` делает картинки, модель `garden.glb` и `map.json`; `export.py` переносит стены и фонари в `src/shared/Garden.luau`. Модель загружается в Studio (Import), затем `place.py` записывает её номера в `src/shared/GardenMesh.model.json`; цвета и материалы даёт `src/client/Garden.client.luau`. После правок в `build.py` модель нужно загрузить заново.
- Карты по порядку: «Док 7», «Москва» (`src/shared/Moscow.luau`, вид в `src/client/Moscow.client.luau`), «Садовый квартал», «Abyss 8» (`src/shared/Abyss.luau`, вид в `src/client/Abyss.client.luau`; детали карты и персонажей собирает `maps/abyss8/convert.py` из файла Studio). Свет каждой карты задаётся через `src/client/MapLight.luau`. Выбор в меню «Уровни», после пройденной смены кнопка «Следующий уровень» (`UiNext.luau`). Карту меняет `buildLevel` в `Main.client.luau`: атрибут `Level` у мира говорит остальным скриптам перестроиться. Гонка только на «Доке 7». Тесты проверяют все карты из `Level.ids`.
- Точка доставки и стрелка к ней: `src/client/Checkpoint.luau`.
- Продолжение проигранного раунда за Robux: `src/server/Continue.server.luau` и `src/client/Continue.luau`. Номер товара в `Config.ContinueProduct`; пока там 0, кнопка есть только в Studio и бесплатна. В гонке продолжения нет.
- Проверить гонку одному: в Studio режим Server & Clients, 2 игрока.
- Рекорды и награды, если появятся, обязан проверять сервер.
