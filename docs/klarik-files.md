# Что где лежит у klarik9107 (текстуры и графика)

| Что | Pull Request | Основные файлы | Инструкция |
|---|---|---|---|
| «Облава» | [40](https://github.com/kurganprevedenie-lgtm/echo-couriers/pull/40) | `src/*/Chase*.luau` | `docs/chase/README.md` |
| «Шахта самоцветов» | [41](https://github.com/kurganprevedenie-lgtm/echo-couriers/pull/41) | `src/*/Mine*.luau`, `src/shared/MineCast/`, `MineParts/` | `maps/mine/README.md` |
| «Аул над облаками» | [42](https://github.com/kurganprevedenie-lgtm/echo-couriers/pull/42) | `src/*/Aul*.luau`, `src/shared/AulCast/` | `maps/aul/README.md` |
| Кухня и чердак | [43](https://github.com/kurganprevedenie-lgtm/echo-couriers/pull/43) | `KitchenCast/`, `KitchenDances`, `KitchenLife.client`, `AtticLife.client`, `ShiftClock` | описание в Pull Request |
| Предметы на дороге | [44](https://github.com/kurganprevedenie-lgtm/echo-couriers/pull/44) | `src/client/ItemsFx.luau`, `ItemsView.luau` | описание в Pull Request |
| Раскраски и наклейки | [45](https://github.com/kurganprevedenie-lgtm/echo-couriers/pull/45) | `Paints.luau`, `CarPaint.luau` | `docs/paints/README.md` |

Всё это уже в `main` (30.12.2026).

## Готовые правки для чужих файлов
Файлы не мои, поэтому это патчи. Владелец накладывает сам: `git apply docs/fixes/имя.patch`.
| Патч | Файл | Зачем |
|---|---|---|
| `travel.patch` | `Main.client.luau` | Из «Луна-парка» (12 поездок) на «Док 7» (8 поездок) посреди переезда каждый кадр была ошибка |
| `village-shadows.patch` | `Village.client.luau` | Деталей с тенью в деревне 231 вместо 3 170, телефону намного легче |

## Проверка всей игры без Studio
`python3 tests/stand/run.py drive`: бот проезжает все карты со сценами и жмёт «Следующий уровень». Две-три минуты.
`python3 tests/stand/run.py weight`: сколько у карт деталей и теней.
Стенд ловит ошибки и зависания, но не видит картинку. Нажать Play в Studio всё равно нужно.

## Правила для моих моделей
- Персонажей рисует код: `python3 maps/characters/build.py`. Файлы в `*Cast/` руками не менять, менять `maps/characters/*.py`.
- `luau -O2 --codegen tests/cast.luau` (Pull Request 43) проверяет персонажей шахты, аула и кухни: не больше 380 деталей у одного
  и 1 900 у восьмерых, ничего не мерцает, видно и на тёмном, и на светлом фоне.
- Деталей на карте: шахта сейчас 3 821, аул 4 409, это вместе с персонажами и живностью. Больше 5 000 не добавляем.
- Две плиты разного цвета в одной плоскости мерцают. Верхнюю поднимай хотя бы на 0.03.
- Тряска, мигание и вращение камеры выключаются, если у игрока стоит атрибут `Calm`.
