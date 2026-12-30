# «Облава»: как устроена и как подключить (klarik9107)

Одиночный режим: собрать 30 посылок по городу и свезти на склад, пока дроны-патрульные тебя ловят.

## Файлы
| Файл | Что в нём |
|---|---|
| `src/shared/Chase.luau` | карта города, предметы, число и скорость дронов на каждой тревоге |
| `src/shared/ChaseRules.luau` | посылки, цены, серия, сложности, звёзды |
| `src/shared/ChaseDrones.luau` | как думает и ездит каждый дрон |
| `src/shared/ChasePlaces.luau` | кусты, ленты, ворота, лавки, люки, мастерская, события |
| `src/client/ChaseMode.luau` | сам раунд: управление, правила вместе, итог |
| `src/client/ChaseView.luau`, `ChaseCity.luau`, `ChasePlacesView.luau` | дома, украшения и особые места |
| `src/client/ChaseDroneView.luau`, `ChaseParcels.luau`, `ChaseGadgets.luau` | модели дронов, посылок и предметов в действии |
| `src/shared/ChaseSky.luau`, `src/client/ChaseWeather.luau` | шесть погод, каждый раунд новая; на езду не влияют |
| `src/shared/ChaseCrew.luau`, `src/client/ChaseRider.luau` | десять водителей: у каждого одна польза, скорость у всех одна |
| `src/shared/ChaseShots.luau`, `src/client/ChaseStage.luau` | камера до старта и в конце раунда |
| `src/shared/ChaseLayout.luau`, `src/client/ChaseFit.luau` | место каждой карточки на любом экране |
| `src/client/ChaseFx.luau` | фары, пыль, камера, грузчики, салют |
| `src/client/ChaseHud.luau`, `ChaseScreen.luau`, `ChasePad.luau` | надписи, подсказки, кнопки телефона |
| `src/client/ChaseCalm.luau` | спокойный режим: без тряски, вращения и мигания |

## Проверки
- `luau tests/chase.luau`: правила, дроны, места, предметы.
- `luau -O2 --codegen tests/chasesoak.luau`: дроны долго ездят наугад, не въезжают в стены и не прыгают.
- `luau tests/chaselayout.luau`: на 16 размерах экрана карточки не налезают и не уходят за край.
- `luau tests/chasestage.luau`: в конце раунда дома не закрывают водителя.
- `luau tests/chasecrew.luau`: у каждого водителя одна своя польза.
- `luau tests/chasesky.luau`: свет не темнее нормы, погода не повторяется подряд.
- `luau -O2 --codegen tests/chase_round.luau`: простой водитель проходит раунд на каждой сложности. Если поменять
  `Chase.DRONES`, `Chase.SPEED` или `Rules.LEVELS` и раунд станет непроходимым, тест упадёт. Одну сложность проверяет
  `luau -O2 --codegen tests/chase_round.luau -a hard`.

## Подключить к ветке `gameplay/night`
После объединения веток: `git apply --3way docs/chase/connect.patch`. Патч добавляет английский перевод 95 надписей в
`LangEn.luau` и семь тестов в `check.yml`. Сам я эти файлы не трогал: у них другие хозяева.
Новый водитель: строка в `ChaseCrew.luau`, его модель должна лежать в `Characters`, а езда в `Riders.luau`.
Новую надпись «Облавы» сразу добавляй в `LangEn.luau`, иначе `tests/lang.py` не пройдёт.

## Сколько деталей
На стенде в разгар раунда около 5 900 объектов вместе с надписями. Больше 6 500 не добавляем.
