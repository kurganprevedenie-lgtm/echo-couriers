"""Переносит стены и фонари из map.json в src/shared/Garden.luau. Старты и доставки в том файле не трогает.
Запуск: python3 maps/garden/export.py   (после build.py)"""
import json, os, re
HERE = os.path.dirname(os.path.abspath(__file__))
FILE = os.path.join(HERE, "../../src/shared/Garden.luau")
data = json.load(open(os.path.join(HERE, "map.json")))
walls, lights = data["walls"], data["lights"]
rows = "".join("\t{ x = %g, z = %g, w = %g, d = %g },\n" % tuple(round(w[k], 2) for k in "xzwd") for w in walls)
text = open(FILE).read()
text, n = re.subn(r"(-- СТЕНЫ НАЧАЛО\n).*?(\s*-- СТЕНЫ КОНЕЦ)", lambda m: m[1] + rows.rstrip("\n") + m[2], text, flags=re.S)
assert n == 1
rows = "".join("\t{ x = %g, y = %g, z = %g, cool = %s },\n" % (l["x"], l["y"], l["z"], str(l["cool"]).lower()) for l in lights)
text, n = re.subn(r"(-- СВЕТ НАЧАЛО\n).*?(\s*-- СВЕТ КОНЕЦ)", lambda m: m[1] + rows.rstrip("\n") + m[2], text, flags=re.S)
assert n == 1
open(FILE, "w").write(text)
print("стен:", len(walls), "фонарей:", len(lights))
