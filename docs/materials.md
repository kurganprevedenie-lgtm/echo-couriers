# Свои PBR-материалы

Сейчас игра берёт материалы самого Roblox: камень, дерево, траву, металл. Они уже с рельефом и шероховатостью.
Ещё лучше будет со своими: 15 штук посчитаны формулами в `src/shared/PbrMaps.luau`. Чужих картинок в них нет.

Скрипт игры не может сам поставить карту нормалей: Roblox разрешает это только загруженным картинкам.
Загружает их владелец игры, один раз:

1. `python3 tests/materials.py ~/Desktop/materials` сделает картинки PNG.
2. В Studio: View, Asset Manager, Bulk Import, выбрать все PNG. Картинки появятся в аккаунте владельца.
3. View, Material Manager, «+»: новый материал с именем `Echo_<имя>`, например `Echo_rock`. Вставить карты Color, Normal, Roughness, у металла ещё Metalness.
4. Base Material и Studs Per Tile взять из `PbrMaps.kinds` (поля `base` и `studs`). Pattern: Organic, если там `organic = true`.

Код менять не нужно: `SurfaceView.client.luau` сам найдёт материал с таким именем в MaterialService.
Можно загрузить только часть, остальные останутся обычными.
