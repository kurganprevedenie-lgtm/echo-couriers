# «Шахта самоцветов» (klarik9107)

Готовая карта: двенадцать доставок, восемь персонажей, грот для сцен, танцы и поезд до следующего уровня.
В меню её пока нет: файлы `Level.luau`, `UiMenu.luau`, `LangEn.luau` и другие принадлежат товарищам.

## Как подключить
`git apply --3way maps/mine/connect.patch`, потом все тесты из `.github/workflows/check.yml` и `luau tests/mine.luau`.

Патч сделан к ветке `gameplay/night`. Он добавляет по нескольку строк:
- `Level.luau`: карта `mine` после чердака;
- `Cutscene.luau`, `Dances.luau`, `Travel.luau`: сцена, танцы, дорога;
- `MapLight`, `Doorstep`, `CarLook`, `Music`: свет, осколки, пыль, музыка (мелодии пока чужих карт);
- `CargoModel.luau`: что лежит в посылках;
- `UiMenu.luau`, `Stars.luau`, `LangEn.luau`: меню, третья звезда (58 секунд), перевод.

Своих питомцев у шахты нет, в меню временно стоит питомец «Дока 7».

## Откуда что берётся
- Детали карты: `python3 maps/mine/convert.py <Gemstone_Mine_Textured.rbxlx>` пишет `src/shared/MineData.luau` и `src/shared/MineParts/`.
- Персонажи: `maps/characters/m_*.py`, `build.py` пишет `src/shared/MineCast/`.
- Стены и маршруты: `src/shared/Mine.luau`, жизнь карты: `src/client/MineLife.luau`.
