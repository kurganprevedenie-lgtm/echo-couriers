# Переносит карту и персонажей из Abyss8_Towers.rbxlx (klarik9107) в файлы игры.
# Запуск из папки проекта: python3 maps/abyss8/convert.py
# Нужен установленный luau. После правок в .rbxlx запустить снова, файлы в src/shared руками не менять.
import json, os, subprocess, tempfile, xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../src/shared")
LIMIT = 120_000  # Studio не принимает скрипты длиннее 200 000 знаков

DUMP = """
local function dump(v)
	if type(v) == "table" then
		local t = {}
		if #v > 0 then
			for i, x in v do t[i] = dump(x) end
			return "[" .. table.concat(t, ",") .. "]"
		end
		for k, x in v do table.insert(t, string.format("%q:", k) .. dump(x)) end
		return "{" .. table.concat(t, ",") .. "}"
	end
	return if type(v) == "string" then string.format("%q", v) else tostring(v)
end
print(dump(require("./data")))
"""


def source(name):
    for item in ET.parse(os.path.join(HERE, "Abyss8_Towers.rbxlx")).getroot().iter("Item"):
        p = {x.get("name"): x.text or "" for x in item.findall("Properties/*")}
        if p.get("Name") == name and "Source" in p:
            return p["Source"]
    raise SystemExit(name + " не найден")


def read(name):
    with tempfile.TemporaryDirectory() as d:
        open(d + "/data.luau", "w").write(source(name))
        open(d + "/dump.luau", "w").write(DUMP)
        return json.loads(subprocess.run(["luau", "dump.luau"], cwd=d, check=True, capture_output=True, text=True).stdout)


def num(v):
    s = f"{v:.4f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def row(values):
    return "{" + ",".join(values) + "}"


HEAD = "-- Собрано программой maps/abyss8/convert.py из Abyss8_Towers.rbxlx (klarik9107). Руками не менять.\n"
SHAPES = ["Block", "Ball", "Cylinder"]
data = read("AbyssMapData")
materials = sorted({p[5] for p in data["parts"]})
colors = sorted({tuple(p[4]) for p in data["parts"]})
rows = []
for name, shape, size, place, color, material, alpha in data["parts"]:
    turn = place[3:]
    if [round(v, 4) for v in turn] == [1, 0, 0, 0, 1, 0, 0, 0, 1]:
        turn = []
    head = [str(SHAPES.index(shape) + 1), str(materials.index(material) + 1), str(colors.index(tuple(color)) + 1), num(alpha)]
    rows.append(row(head + [num(max(v, 0.05)) for v in size] + [num(v) for v in place[:3] + turn]))

folder = os.path.join(OUT, "AbyssParts")
os.makedirs(folder, exist_ok=True)
for old in os.listdir(folder):
    os.remove(os.path.join(folder, old))
chunks, size = [[]], 0
for r in rows:
    if size + len(r) > LIMIT:
        chunks.append([])
        size = 0
    chunks[-1].append(r)
    size += len(r) + 2
for i, chunk in enumerate(chunks, 1):
    open(f"{folder}/Part{i}.luau", "w").write(HEAD + "return {\n" + ",\n".join(chunk) + ",\n}\n")
with open(os.path.join(OUT, "AbyssData.luau"), "w") as f:
    f.write(HEAD + "-- Деталь в AbyssParts: форма, материал, цвет (номера отсюда), прозрачность, размер, место, поворот.\nreturn {\n")
    f.write("\tshapes = { " + ", ".join(f'"{s}"' for s in SHAPES) + " },\n")
    f.write("\tmaterials = { " + ", ".join(f'"{m}"' for m in materials) + " },\n")
    f.write("\tcolors = {\n" + "".join("\t\t{ %d, %d, %d },\n" % c for c in colors) + "\t},\n")
    f.write("\troads = {\n" + "".join("\t\t{ " + ", ".join("{ %s, %s }" % (num(p[0]), num(p[1])) for p in road) + " },\n" for road in data["roads"]) + "\t},\n}\n")


def limb(who, name, group, glow, size, place):
    """Имя детали по её месту: танцы двигают Head, Arm_L, Arm_R и Pearl отдельно от тела."""
    x, y, z = place[:3]
    side = "Arm_L" if x < 0 else "Arm_R"
    if glow and "Eye" in group:
        return "Eye_Neon"
    if group == "Head":
        return "Head"
    if who == "klesh":  # краб: глаза на стебельках и клешни
        if y >= 3.2 and abs(x) < 1.6:
            return "Head"
        return side if abs(x) >= 1.6 and y >= 1.55 and z <= -0.15 else "Body"
    if who == "okto":  # осьминог: щупальца слева и справа
        if y >= 2.8 and max(size) > 3 or y >= 3:
            return "Head"
        return side if abs(x) >= 0.7 and max(size) < 2 else "Body"
    if who == "mayak":  # медуза: щупальца под куполом
        return side if y < 3 and max(size) <= 1 and (x * x + z * z) ** 0.5 < 1.75 and abs(x) > 0.25 else "Body"
    if who == "naut":  # раковина движется вместе с головой
        if glow and z < -1.4 and max(size) > 1:
            return "Pearl"
        if z >= 0.05 and y > 1.4 or abs(z + 0.549) < 0.01:
            return "Head"
    if abs(x) >= 0.95 and (0.95 <= y < 2.5 or 2.5 <= y < 2.85 and z < -0.5):
        return side
    if y >= 2.5 or who == "baty" and y > 1.8 and z < -1.2:  # у Бати борода
        return "Head"
    return "Body"


people = read("AbyssCharacterData")
with open(os.path.join(OUT, "AbyssCharacters.luau"), "w") as f:
    f.write(HEAD + "-- Деталь: имя, форма, светится ли, размер, место и поворот, цвет.\nreturn {\n")
    for who in sorted(people):
        f.write(f"\t{who} = {{\n")
        for name, group, shape, size, place, color, glow in people[who]:
            part = limb(who, name, group, glow, size, place)
            f.write("\t\t{ " + f'"{part}", "{shape}", {"true" if glow else "false"}, ' + ", ".join(num(max(v, 0.05)) for v in size) + ", " + ", ".join(num(v) for v in place) + ", " + ", ".join(str(v) for v in color) + " },\n")
        f.write("\t},\n")
    f.write("}\n")
print(len(rows), "деталей,", len(chunks), "файлов,", len(colors), "цветов, персонажей:", len(people))
