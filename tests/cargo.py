"""У каждого персонажа есть содержимое посылки в CargoModel.luau. Запуск: python3 tests/cargo.py"""
import glob,re
routes=set()
for f in ("Level","Moscow","Garden","Abyss","LevelVillage","Kitchen","Attic","Mine","Aul","IcePort","Volcano","Airport","Lunapark"):
    routes|={m.group(1) for l in open(f"src/shared/{f}.luau") if "after = " in l and (m:=re.search(r'id = "(\w+)"',l))}
routes|=set(re.findall(r'^\s*route\("(\w+)"',open("src/shared/Garden.luau").read(),re.M))  # в «Садовом квартале» маршруты записаны короче
have=set(re.findall(r'^function C\.(\w+)\(k\)',open("src/shared/CargoModel.luau").read(),re.M))
assert len(routes)>=95,"не нашёл маршруты"
assert not routes-have,"нет посылки: "+", ".join(sorted(routes-have))
assert not have-routes,"лишняя посылка: "+", ".join(sorted(have-routes))
print("OK: посылок",len(have))
