# Игра не должна зависнуть на старте.
# Main.client.luau сначала подключает файлы, а мир EchoCouriersWorld создаёт потом. Если подключённый файл
# (сам или через другие) ждёт этот мир в верхних строках, обе стороны ждут друг друга вечно.
import os, re, sys

WORLD = 'WaitForChild("EchoCouriersWorld"'
where = {}
for folder in ("src/client", "src/shared"):
    for base, _, files in os.walk(folder):
        for f in files:
            if f.endswith(".luau"):
                where.setdefault(f[:-5], os.path.join(base, f))

def top(path):
    # Верхний уровень файла: строки без отступа. Тела функций у нас всегда с отступом.
    return [l for l in open(path, encoding="utf-8") if l[:1] not in ("\t", " ", "-")]

def needs(lines):
    for l in lines:
        if "require(" in l:
            names = re.findall(r'WaitForChild\("([^"]+)"\)', l)
            if names and names[-1] in where:
                yield names[-1]

main = open("src/client/Main.client.luau", encoding="utf-8").read()
cut = main.index('world.Name = "EchoCouriersWorld"')
start = [l for l in main[:cut].splitlines() if l[:1] not in ("\t", " ", "-")]
seen, queue, bad = {}, [(n, "Main") for n in needs(start)], []
while queue:
    name, chain = queue.pop()
    if name in seen:
        continue
    seen[name] = True
    chain += " > " + name
    lines = top(where[name])
    if any(WORLD in l for l in lines):
        bad.append(chain)
    queue += [(n, chain) for n in needs(lines)]
assert len(seen) > 20, "тест не нашёл подключённые файлы: %d" % len(seen)
if bad:
    sys.exit("Игра зависнет на старте, эти файлы ждут мир раньше времени:\n" + "\n".join(bad))
print("OK: старт без зависания, проверено файлов: %d" % len(seen))
