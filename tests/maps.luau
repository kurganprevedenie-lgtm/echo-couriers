-- Список карт для проверки по частям: luau tests/maps.luau
print(table.concat(require("../src/shared/Level").ids, " "))
