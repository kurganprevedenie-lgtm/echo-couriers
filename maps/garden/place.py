"""Берёт импортированный garden.glb из сохранённого файла Studio и делает src/shared/GardenMesh.model.json.
Запуск: python3 maps/garden/place.py файл.rbxl   (нужен rojo)
Места и размеры деталей берём из map.json, из Studio только номера моделей."""
import json, os, subprocess, sys, tempfile
import xml.etree.ElementTree as ET
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../src/shared/GardenMesh.model.json")
want = json.load(open(os.path.join(HERE, "map.json")))["parts"]
ids = {}
with tempfile.TemporaryDirectory() as tmp:
    os.mkdir(os.path.join(tmp, "ws"))
    json.dump({"name": "x", "tree": {"$className": "DataModel", "Workspace": {"$path": "ws"}}}, open(os.path.join(tmp, "default.project.json"), "w"))
    subprocess.run(["rojo", "syncback", "--non-interactive", "--input", os.path.abspath(sys.argv[1]), tmp], check=True)
    xml = os.path.join(tmp, "place.rbxlx")
    subprocess.run(["rojo", "build", tmp, "-o", xml], check=True)
    for item in ET.parse(xml).iter("Item"):
        if item.get("class") != "MeshPart": continue
        props = {p.get("name"): p for p in item.find("Properties")}
        name = props["Name"].text
        mesh = "".join((props.get("MeshId") if props.get("MeshId") is not None else props["MeshContent"]).itertext()).strip()
        size = props.get("InitialSize")
        if name in want and mesh:
            ids.setdefault(name, (mesh, [float(size.find(k).text) for k in "XYZ"] if size is not None else None))
missing = sorted(set(want) - set(ids))
if missing: sys.exit("в файле нет деталей: " + ", ".join(missing))
# Studio при импорте glTF разворачивает каждую деталь на 180 градусов вокруг Y, поворачиваем обратно.
children = []
for name, (mesh, initial) in sorted(ids.items()):
    x, y, z = want[name]["center"]
    children.append({"name": name, "className": "MeshPart", "properties": {
        "MeshId": mesh, "Size": want[name]["size"], "InitialSize": initial or want[name]["size"],
        "CFrame": [x, y, z, -1, 0, 0, 0, 1, 0, 0, 0, -1], "Anchored": True, "CanCollide": False, "CanQuery": False, "CanTouch": False}})
json.dump({"className": "Folder", "children": children}, open(OUT, "w"), indent=1)
print("деталей:", len(children))
