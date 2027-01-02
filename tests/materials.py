"""Делает картинки PBR-материалов из src/shared/PbrMaps.luau. Из папки проекта: python3 tests/materials.py ПАПКА [СТОРОНА]
Что потом с ними делать: docs/materials.md. Чужих картинок здесь нет, всё посчитано из шума. Нужен luau (или путь в LUAU)."""
import os, struct, subprocess, sys, zlib

if len(sys.argv) < 2:
    sys.exit(__doc__)
OUT, SIZE = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 512
CODE = """local P = require("../src/shared/PbrMaps")
local names = {} for k in P.kinds do table.insert(names, k) end table.sort(names)
for _, k in names do
	local m = P.bake(k, %d, 1)
	for _, item in { { "Color", m.color }, { "Normal", m.normal }, { "Roughness", m.rough }, { "Metalness", m.metal } } do
		if item[2] then
			print(k .. "_" .. item[1])
			local b, row = item[2], {}
			for i = 0, buffer.len(b) - 4, 4 do table.insert(row, string.format("%%02x%%02x%%02x", buffer.readu8(b, i), buffer.readu8(b, i + 1), buffer.readu8(b, i + 2))) end
			print(table.concat(row))
		end
	end
end""" % SIZE
tmp = "tests/_materials.luau"
with open(tmp, "w") as f:
    f.write(CODE)
try:
    lines = subprocess.run([os.environ.get("LUAU", "luau"), "-O2", "--codegen", tmp], check=True, capture_output=True, text=True).stdout.split("\n")
finally:
    os.remove(tmp)


def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))


os.makedirs(OUT, exist_ok=True)
count = 0
for name, pixels in zip(lines[::2], lines[1::2]):
    raw = bytes.fromhex(pixels)
    rows = b"".join(b"\0" + raw[y * SIZE * 3:(y + 1) * SIZE * 3] for y in range(SIZE))
    with open(os.path.join(OUT, f"Echo_{name}.png"), "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(rows, 6)) + chunk(b"IEND", b""))
    count += 1
print(f"OK: картинок {count}, папка {OUT}")
