# «Чердак после полуночи» (klarik9107): берёт карту и персонажей из файла игры Midnight_Attic и переводит в наш вид.
# Запуск из папки проекта: python3 maps/attic/convert.py путь/Midnight_Attic_Playable.rbxlx
# Файл игры лежит в Pull Request 29. Пишет src/shared/AtticData.luau и src/shared/AtticCharacterData.luau.
import os
import re
import sys
import xml.etree.ElementTree as ET

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../src/shared/")
IDS = {"baty": "zayac", "klesh": "lira", "lumen": "kit", "manta": "tim", "okto": "utka", "naut": "knop", "aqua": "kubik", "mayak": "uh"}


def span(*ranges):
    return {i for a, b in ranges for i in range(a, b + 1)}


# Какие детали двигаются в танце вместе: номера строк в исходнике. Остальное туловище.
GROUPS = {
    "zayac": {"Arm_L": span((8, 9), (32, 34)), "Arm_R": span((2, 3)), "Head": span((4, 5), (10, 11), (14, 28))},
    "lira": {"Arm_L": span((23, 26)), "Arm_R": span((19, 22)), "Head": span((28, 55))},
    "kit": {"Wing_L": span((10, 10)), "Wing_R": span((3, 3)), "Tail": span((4, 4), (11, 11)), "Head": span((1, 2), (5, 9), (12, 16), (25, 30))},
    "tim": {"Arm_L": span((7, 9)), "Arm_R": span((2, 4)), "Head": span((19, 40))},
    "utka": {"Wing_L": span((3, 3)), "Wing_R": span((1, 1)), "Key": span((21, 22)), "Head": span((5, 20))},
    "knop": {"Arm_L": span((7, 8)), "Arm_R": span((6, 6), (9, 9), (29, 30)), "Head": span((10, 28))},
    "kubik": {"Arm_L": span((11, 15)), "Arm_R": span((5, 9)), "Head": span((17, 42))},
    "uh": {"Arm_L": span((8, 11)), "Arm_R": span((2, 5)), "Head": span((14, 37))},
}


def sources(path):
    found = {}
    for item in ET.parse(path).iter("Item"):
        props = item.find("Properties")
        if props is None:
            continue
        name = source = None
        for p in props:
            if p.get("name") == "Name":
                name = p.text
            elif p.get("name") == "Source":
                source = p.text
        if source:
            found[name] = source
    return found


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
        return {"true": True, "false": False}.get(m.group(), None) if m.group() in ("true", "false") else float(m.group())

    return value()



def lua(v):
    if isinstance(v, str):
        return f'"{v}"'
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(round(v, 4) + 0.0).removesuffix(".0")
    return "{" + ",".join(map(lua, v)) + "}"


def shape(kind, size):  # деталь-шар в Roblox всегда круглая, вытянутые шары рисуем иначе
    return "Egg" if kind == "Ball" and max(size) - min(size) > 0.01 else kind


def row(p):  # форма, размер, место, цвет, материал, прозрачность
    return [shape(p[1], p[2]), p[2], p[3], p[4], p[5], p[6]]


def main(path):
    found = sources(path)
    data = parse(found["AbyssMapData"])
    head = "-- Собрано программой maps/attic/convert.py. Руками не менять.\n"

    parts, dancer = [], []
    marks = 0
    for i, p in enumerate(data["parts"]):
        if 61 <= i <= 78:
            continue  # маленькое окно и балки: большое окно стоит в AtticRoom
        if i >= 702:
            marks += 1  # нарисованные на полу кружки: точку доставки показывает сама игра
            continue
        # Балерина на шкатулке крутится
        (dancer if p[0].startswith("0 ") and p[3][1] > 13.7 else parts).append(row(p))
    assert marks == 80, marks
    with open(OUT + "AtticData.luau", "w") as f:
        f.write(head + "-- Детали: форма, размер, место, цвет, материал, прозрачность.\nreturn {\n")
        for name, rows in (("parts", parts), ("dancer", dancer)):
            f.write(f"\t{name} = {{\n" + "".join(f"\t\t{lua(r)},\n" for r in rows) + "\t},\n")
        f.write("\tcars = {\n")
        for car in ("engine", "coal", "mail"):
            f.write("\t\t{\n" + "".join(f"\t\t\t{lua(row(p))},\n" for p in data["cars"][car]) + "\t\t},\n")
        f.write("\t},\n")
        for name in ("roads", "track", "spans", "crossings", "loopLength"):
            f.write(f"\t{name} = {lua(data[name])},\n")
        f.write("}\n")

    people = parse(found["AbyssCharacterData"])
    with open(OUT + "AtticCharacterData.luau", "w") as f:
        f.write(head + "-- Детали персонажей: имя, форма, размер, место, цвет. По имени танец знает, что двигать.\nreturn {\n")
        for old, new in IDS.items():
            f.write(f"\t{new} = {{\n")
            for i, (name, group, kind, size, place, color, _) in enumerate(people[old]):
                body = next((g for g, rows in GROUPS[new].items() if i in rows), "Body")
                if group == "Eye" or name == "Eye shell":
                    body = "Eye_Neon"  # белки и блики: у эха они светятся
                size = [max(0.05, s) for s in size]
                f.write(f"\t\t{lua([body, shape(kind, size), size, place, color])},\n")
            f.write("\t},\n")
        f.write("}\n")
    print("карта:", len(parts) + len(dancer), "персонажи:", {IDS[k]: len(v) for k, v in people.items()})


main(sys.argv[1])
