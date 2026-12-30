# «Шахта самоцветов» (klarik9107): берёт детали карты из файла Studio и переводит в наш вид.
# Запуск из папки проекта: python3 maps/mine/convert.py путь/Gemstone_Mine_Textured.rbxlx
# Файл лежит в ветке graphics/gemstone-mine. Пишет src/shared/MineData.luau и src/shared/MineParts/.
import os
import re
import sys
import xml.etree.ElementTree as ET

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../src/shared/")
HEAD = "-- Собрано программой maps/mine/convert.py (klarik9107). Руками не менять.\n"
PER_FILE = 1600
# Нарисованные на полу кружки старта и доставки: их показывает сама игра.
MARKS = [(-63, -43), (0, -49), (64, -43), (-69, -21), (69, 22), (-64, 42), (64, 42), (18, 30),
         (0, 78), (-79, 81), (79, 81), (-79, -82), (79, -82), (0, -80), (69, -43), (-69, 42)]


def source(path, wanted):
    for item in ET.parse(path).iter("Item"):
        props = {p.get("name"): p.text for p in item.find("Properties") or []}
        if props.get("Name") == wanted:
            return props["Source"]
    sys.exit("нет скрипта " + wanted)


def parse(s):  # таблицы Luau без кода
    s = s[s.index("return") + 6:]
    pos = 0
    keyed = re.compile(r'\["([^"]+)"\]\s*=|(\w+)\s*=')
    word = re.compile(r"[-\w.+]+")

    def value():
        nonlocal pos
        while s[pos] in " \t\r\n,;":
            pos += 1
        if s[pos] == "{":
            pos += 1
            items, table = [], {}
            while True:
                while s[pos] in " \t\r\n,;":
                    pos += 1
                if s[pos] == "}":
                    pos += 1
                    return table or items
                m = keyed.match(s, pos)
                if m:
                    pos = m.end()
                    table[m.group(1) or m.group(2)] = value()
                else:
                    items.append(value())
        if s[pos] == '"':
            end = s.index('"', pos + 1)
            text = s[pos + 1:end]
            pos = end + 1
            return text
        m = word.match(s, pos)
        pos = m.end()
        return float(m.group())

    return value()


def num(v):
    t = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if t in ("-0", "") else t


def index(table, key):
    if key not in table:
        table[key] = len(table) + 1
    return table[key]


def main(path):
    data = parse(source(path, "AbyssMapData"))
    shapes, materials, colors, rows = {}, {}, {}, []
    marks, tops = 0, {}
    for name, shape, size, place, color, material, alpha in data["parts"]:
        x, y, z = place[:3]
        if name in ("Panel", "Band", "Filigree") and y < 0.7 and max(size) < 9 and any((x - a) ** 2 + (z - b) ** 2 < 21 for a, b in MARKS):
            marks += 1
            continue
        if name == "Cavern backdrop" or max(size) > 300:
            continue  # даль и дно строит Mine.client.luau
        # В Roblox шар и цилиндр всегда круглые, вытянутые рисуем сеткой внутри блока.
        if shape == "Ball" and max(size) - min(size) > 0.01:
            shape = "Egg"
        if shape == "Cylinder" and abs(size[1] - size[2]) > 0.01:
            shape = "Can"
        # Плита на плите в одной плоскости мерцает: та, что лежит позже, чуть выше.
        if shape == "Block" and max(size[0], size[2]) > 6:
            key = (round(x, 2), round(y + size[1] / 2, 2), round(z, 2))
            if key in tops:
                place = [x, y + 0.04 * tops[key], z] + list(place[3:])
            tops[key] = tops.get(key, 0) + 1
        row = [index(shapes, shape), index(materials, material), index(colors, tuple(int(c) for c in color)), alpha]
        row += [max(0.05, s) for s in size] + place[:3]
        if any(abs(a - b) > 1e-4 for a, b in zip(place[3:], (1, 0, 0, 0, 1, 0, 0, 0, 1))):
            row += place[3:]
        rows.append("{" + ",".join(map(num, row)) + "},")

    folder = OUT + "MineParts/"
    os.makedirs(folder, exist_ok=True)
    for old in os.listdir(folder):
        os.remove(folder + old)
    for n in range(0, len(rows), PER_FILE):
        with open(f"{folder}Part{n // PER_FILE + 1}.luau", "w") as f:
            f.write(HEAD + "return {\n" + "\n".join(rows[n:n + PER_FILE]) + "\n}\n")
    quoted = lambda table: "{ " + ", ".join(f'"{k}"' for k in table) + " }"
    with open(OUT + "MineData.luau", "w") as f:
        f.write(HEAD + "-- Деталь в MineParts: форма, материал, цвет (номера отсюда), прозрачность, размер, место, поворот.\nreturn {\n")
        f.write(f"\tshapes = {quoted(shapes)},\n\tmaterials = {quoted(materials)},\n\tcolors = {{\n")
        f.write("".join("\t\t{ %d, %d, %d },\n" % c for c in colors))
        f.write("\t},\n\troads = {\n")
        for road in data["roads"]:
            f.write("\t\t{ " + ", ".join("{ " + ", ".join(map(num, p[:2])) + " }" for p in road) + " },\n")
        f.write("\t},\n}\n")
    print("деталей:", len(rows), "кружков убрано:", marks, "цветов:", len(colors))


main(sys.argv[1])
