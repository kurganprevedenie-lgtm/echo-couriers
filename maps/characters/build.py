"""Собирает персонажей «Чердака», «Деревни» и «Аула» из простых деталей.
Чердак, деревня и шахта: python3 maps/characters/build.py
Аул: python3 maps/characters/build.py файл_уровня.rbxlx (меняет персонажей прямо в этом файле)
Персонажи: t_*.py чердак, v_*.py деревня, m_*.py шахта, a_*.py аул. Инструменты в geo.py, folk.py, bot.py, рост в cast.py."""
import json, pathlib, re, sys
from xml.sax.saxutils import escape, unescape
sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
import cast

SHARED = HERE.parent.parent / "src" / "shared"
AUL = {"leila": "baty", "timur": "klesh", "amina": "lumen", "murad": "manta", "zara": "okto", "ruslan": "naut", "rashid": "aqua", "madina": "mayak"}
num = lambda v: "0" if abs(v) < 5e-5 else f"{v:.4f}".rstrip("0").rstrip(".")
nums = lambda v: "{" + ",".join(num(x) for x in v) + "}"
size = lambda s: [max(0.05, v) for v in s]

def attic():
    out = ["-- Собрано программой maps/characters/build.py. Руками не менять.", "-- Детали персонажей: имя, форма, размер, место, цвет, материал. По имени танец знает, что двигать.", "return {"]
    for key, rows in cast.build(None, "attic").items():
        out.append(f"\t{key} = {{")
        out += [f'\t\t{{"{n}","{s}",{nums(size(z))},{nums(cf)},{nums(c)},"{m}"}},' for n, s, z, cf, c, m in rows]
        out.append("\t},")
    (SHARED / "AtticCharacterData.luau").write_text("\n".join(out + ["}", ""]))

def lazy(group):  # каждый персонаж в своём файле src/shared/MineCast/id.luau: грузится, только когда нужен
    folder = SHARED / f"{group.capitalize()}Cast"
    folder.mkdir(exist_ok=True)
    for key, rows in cast.build(None, group).items():
        out = ["-- Собрано программой maps/characters/build.py. Руками не менять.", "-- Детали: имя, форма, размер, место, цвет, материал. По имени танец знает, что двигать.", "return {"]
        out += [f'\t{{"{n}","{s}",{nums(size(z))},{nums(cf)},{nums(c)},"{m}"}},' for n, s, z, cf, c, m in rows]
        (folder / f"{key}.luau").write_text("\n".join(out + ["}", ""]))

def village():
    for key, rows in cast.build(None, "village").items():
        parts = []
        for n, s, z, cf, c, m in rows:
            p = {"Anchored": True, "CanCollide": False, "CanTouch": False, "Size": [round(v, 4) for v in size(z)], "CFrame": [round(v, 5) for v in cf], "Color": [round(v / 255, 4) for v in c], "Material": m}
            part = {"name": n, "className": "WedgePart" if s == "Wedge" else "Part", "properties": p}
            if s in ("Ball", "Cylinder"):
                p["Shape"] = s
            if s == "Egg":  # вытянутый шар: блок со сферой внутри
                part["children"] = [{"name": "Mesh", "className": "SpecialMesh", "properties": {"MeshType": "Sphere"}}]
            parts.append(part)
        (SHARED / "Characters" / f"village_{key}.model.json").write_text(json.dumps({"className": "Model", "children": parts}, separators=(",", ":")) + "\n")

def swap(text, module, change):
    at = text.index(f'<string name="Name">{module}</string>')
    m = re.compile(r'(<ProtectedString name="Source">)(.*?)(</ProtectedString>)', re.S).search(text, text.rfind("<Item ", 0, at))
    old = m.group(2)
    cdata = old.startswith("<![CDATA[")
    new = change(old[9:-3] if cdata else unescape(old, {"&quot;": '"', "&apos;": "'"}))
    return text[: m.start(2)] + (f"<![CDATA[{new}]]>" if cdata else escape(new)) + text[m.end(2) :]

def aul(path):
    out = ["-- Собрано программой maps/characters/build.py. Руками не менять.", "return {"]
    for key, rows in cast.build(None, "aul").items():
        out.append(f'\t["{AUL[key]}"] = {{')
        for n, s, z, cf, c, m in rows:
            group = "Head" if n == "Eye_Neon" else n
            out.append(f'\t\t{{"{group}","{group}","{"Ball" if s == "Egg" else s}",{nums(size(z))},{nums(cf)},{nums(c)},{"true" if m == "Neon" else "false"},"{m}"}},')
        out.append("\t},")
    def factory(s):
        for a, b in (('local part = Instance.new("Part")', 'local part: any = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")'), ('if material and material ~= "Neon" then', "if material then")):
            if b not in s:
                assert a in s, a
                s = s.replace(a, b)
        return s
    text = swap(path.read_text(), "AbyssCharacterData", lambda _: "\n".join(out + ["}", ""]))
    path.write_text(swap(text, "AbyssCharacterFactory", factory))

if len(sys.argv) > 1:
    aul(pathlib.Path(sys.argv[1]))
else:
    attic()
    village()
    lazy("mine")
    lazy("aul")
    lazy("kitchen")
