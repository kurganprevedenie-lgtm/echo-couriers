# «Шахта самоцветов» (klarik9107)

Готовая карта: двенадцать доставок, восемь персонажей, грот для сцен, танцы и поезд до следующего уровня.
Карта в `main` и в меню, стоит после «Чердака». Проверка: `luau tests/mine.luau`.

Где о ней написано в общих файлах:
- `Level.luau`: карта `mine` после чердака;
- `Cutscene.luau`, `Dances.luau`, `Travel.luau`: сцена, танцы, дорога;
- `MapLight`, `Doorstep`, `CarLook`, `Music`: свет, осколки, пыль, музыка (мелодии пока чужих карт);
- `CargoModel.luau`: что лежит в посылках;
- `UiMenu.luau`, `Stars.luau`, `LangEn.luau`: меню, третья звезда (58 секунд), перевод.

Своих питомцев у шахты нет, в меню временно стоит питомец «Дока 7».

## Откуда что берётся
- Детали карты: `python3 maps/mine/convert.py <Gemstone_Mine_Textured.rbxlx>` пишет `src/shared/MineData.luau` и `src/shared/MineParts/`. Потом `python3 maps/slim.py Mine`: убирает невидимое.
- Персонажи: `maps/characters/m_*.py`, `build.py` пишет `src/shared/MineCast/`.
- Стены и маршруты: `src/shared/Mine.luau`, жизнь карты: `src/client/MineLife.luau`.
