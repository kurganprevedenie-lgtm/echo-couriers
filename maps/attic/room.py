# Чердак вокруг карты «Чердак после полуночи» (klarik9107): пол, окно с луной, балки, лампа, сундуки, книги и старые вещи.
# Запуск из папки проекта: python3 maps/attic/room.py
# Пишет src/shared/AtticRoom.luau. Править размеры и цвета нужно здесь.
# Карта стоит в центре: x и z от -102 до 102, её пол y = 0. Спереди (z больше 102) всё низкое: там камера.
import math
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../src/shared/AtticRoom.luau")
FLOOR, BACK, SIDE = -14, -215, 270
rows = []


def add(shape, x, y, z, sx, sy, sz, color, material="SmoothPlastic", turn=(0, 0, 0)):
    rows.append((shape, x, y, z, sx, sy, sz, *color, material, *turn))


def box(*a, **k):
    add("Block", *a, **k)


def egg(*a, **k):
    add("Egg", *a, **k)


def can(x, y, z, d, h, color, material="SmoothPlastic"):  # стоячий цилиндр
    add("Cylinder", x, y, z, h, d, d, color, material, (0, 0, 90))


def disc(x, y, z, d, h, color, material="SmoothPlastic"):  # круг лицом к камере
    add("Cylinder", x, y, z, h, d, d, color, material, (0, 90, 0))


WOOD, DARK, PALE = (112, 76, 66), (66, 46, 54), (156, 110, 82)
BRASS, CREAM, RED = (206, 160, 88), (232, 212, 178), (160, 66, 62)
TEAL, PLUM, BLUE = (62, 112, 112), (104, 74, 116), (72, 88, 132)
MOON, GLOW = (196, 214, 240), (255, 206, 130)

# Широкие доски пола и помост, на котором разложены игрушки
box(0, FLOOR - 2, 40, 2 * SIDE + 60, 2, 560, (40, 30, 44))
for i in range(14):
    x = -253 + i * 39
    box(x, FLOOR - 0.6 + (i % 3) * 0.15, 40, 38, 1.2, 560, [(84, 60, 62), (92, 66, 64), (78, 56, 60)][i % 3], "Wood")
box(0, -7.5, 0, 208, 13, 208, DARK, "Wood")
for s in (-1, 1):
    box(0, -3, s * 104.2, 209, 2, 1, PALE)
    box(s * 104.2, -3, 0, 1, 2, 209, PALE)

# Задняя стена и скаты крыши
box(0, 70, BACK - 3, 2 * SIDE + 60, 176, 4, (72, 56, 78), "Wood")
for i in range(17):
    box(-272 + i * 34, 70, BACK - 0.6, 2, 175.9, 1.4, (60, 46, 68))
for s in (-1, 1):
    box(s * (SIDE + 8), 46, 0, 6, 190, 470, (76, 58, 80), "Wood", (0, 0, s * 24))
    for k in range(6):  # стропила
        box(s * (SIDE - 2), 46, -196 + k * 72, 9, 196, 9, WOOD, "Wood", (0, 0, s * 24))
box(0, 140, BACK + 6, 2 * SIDE - 60, 10, 10, WOOD, "Wood")

# Круглое окно с луной, рамой и полосой лунного света на полу
disc(0, 72, BACK + 0.5, 108, 3, PALE, "Wood")
disc(0, 72, BACK + 1.5, 98, 3, (34, 48, 92), "SmoothPlastic")
disc(20, 84, BACK + 2.4, 34, 3, MOON, "Neon")
disc(28, 89, BACK + 2.9, 27, 3, (34, 48, 92))
for x, y in ((-30, 96), (-16, 60), (-34, 72), (12, 52), (36, 60), (-6, 104), (30, 110)):
    egg(x, y, BACK + 4, 1.6, 1.6, 0.6, MOON, "Neon")
box(0, 72, BACK + 5, 4, 100, 3, PALE, "Wood")
box(0, 72, BACK + 5, 100, 4, 3, PALE, "Wood")
box(0, 15, BACK + 8, 78, 4, 14, PALE, "Wood")
for s in (-1, 1):  # занавески
    for k in range(4):
        egg(s * (54 + k * 6), 66, BACK + 7 + k % 2 * 2, 8, 110, 5, RED if k % 2 else (178, 82, 74), "Fabric")
box(0, 126, BACK + 8, 150, 3, 3, BRASS)

# Торшер слева сзади
can(-158, FLOOR + 1.5, -128, 34, 3, BRASS)
can(-158, 24, -128, 3, 74, BRASS)
can(-158, 62, -128, 34, 22, GLOW, "Neon")
can(-158, 74, -128, 38, 3, RED)
can(-158, 50, -128, 48, 3, RED)

# Стопка чемоданов справа сзади
for k, (w, h, d, c, t) in enumerate(((84, 26, 52, (126, 78, 58), 4), (70, 22, 46, TEAL, -7), (54, 18, 38, RED, 9))):
    y = FLOOR + [13, 37, 57][k]
    box(158, y, -138, w, h, d, c, "SmoothPlastic", (0, t, 0))
    for s in (-1, 1):
        box(158 + s * w * 0.3, y, -138, 5, h + 0.8, d + 0.8, BRASS, turn=(0, t, 0))
    box(158, y + 1, -138 + d / 2 + 2, 14, 4, 4, DARK, turn=(0, t, 0))

# Книги слева
for k, (w, d, h, c, t) in enumerate(((62, 46, 11, PLUM, 6), (56, 42, 9, TEAL, -9), (58, 40, 12, (178, 112, 66), 14), (46, 34, 8, BLUE, -4))):
    y = FLOOR + [5.5, 15.5, 26, 36][k]
    box(-160, y, -20, w, h, d, c, turn=(0, t, 0))
    box(-158.4, y, -20, w, h - 3, d - 2.5, CREAM, turn=(0, t, 0))
# Очки на книгах
for s in (-1, 1):
    add("Cylinder", -160 + s * 7, 26.4, -18, 1, 12, 12, BRASS, "Metal", (0, 0, 90))
    add("Cylinder", -160 + s * 7, 26.6, -18, 1, 9.6, 9.6, (150, 190, 206), "SmoothPlastic", (0, 0, 90))
box(-160, 26.6, -18, 4, 1, 1.4, BRASS)

# Старое кресло справа
box(166, 2, 14, 66, 22, 60, PLUM, "Fabric")
box(190, 28, 14, 20, 56, 62, (118, 86, 130), "Fabric")
for s in (-1, 1):
    box(164, 18, 14 + s * 31, 62, 16, 12, (118, 86, 130), "Fabric")
    add("Cylinder", 133, 20, 14 + s * 31, 4, 17, 17, BRASS, "SmoothPlastic", (0, 0, 0))
egg(160, 16, 14, 50, 14, 48, (136, 100, 146), "Fabric")
egg(176, 32, 6, 14, 34, 34, TEAL, "Fabric", (0, 0, -18))

# Мяч, клубок и кегли
egg(-150, FLOOR + 21, 62, 42, 42, 42, RED)
for t in (0, 60, 120):
    add("Cylinder", -150, FLOOR + 21, 62, 5, 42.6, 42.6, CREAM, "SmoothPlastic", (0, t, 20))
for k, (x, z) in enumerate(((146, 74), (160, 84), (142, 92))):
    egg(x, FLOOR + 13, z, 11, 26, 11, CREAM)
    egg(x, FLOOR + 28, z, 7.5, 9, 7.5, CREAM)
    can(x, FLOOR + 23.5, z, 6.6, 2, RED)

# Книги и коробки по углам
for s in (-1, 1):
    x = s * 226
    for k, (w, h, d, dx, y, dz, t) in enumerate(((52, 34, 44, 0, 17, 0, 8), (40, 28, 36, -3, 48, 2, -12), (28, 20, 26, 4, 72, -2, 20))):
        c = ((188, 140, 98), (172, 124, 88), (202, 156, 110))[(k + (s > 0)) % 3]
        a = math.radians(t * s)
        box(x + dx, FLOOR + y, -184 + dz, w, h, d, c, turn=(0, t * s, 0))
        box(x + dx, FLOOR + y + 0.3, -184 + dz, 6, h + 0.5, d + 0.6, (224, 196, 150), turn=(0, t * s, 0))
        box(x + dx + math.sin(a) * (d / 2 + 0.3) + math.cos(a) * w * 0.28, FLOOR + y, -184 + dz + math.cos(a) * (d / 2 + 0.3) - math.sin(a) * w * 0.28, w * 0.24, h * 0.3, 0.6, CREAM, turn=(0, t * s, 0))
    # открытая коробка с ёлочными шарами
    x = s * 214
    box(x, FLOOR + 1, 96, 44, 2, 36, (150, 106, 78))
    for t in (-1, 1):
        box(x + t * 21.4, FLOOR + 11, 96, 1.6, 22, 36, (188, 140, 98))
        box(x, FLOOR + 11, 96 + t * 17.4, 44, 21.9, 1.6, (176, 128, 90))  # чуть ниже боковых стенок, чтобы края не мерцали
        box(x + t * 29, FLOOR + 20, 96, 17, 1.2, 36, (204, 158, 112), turn=(0, 0, -t * 24))
    for k, (dx, dz, d, c) in enumerate(((-12, -6, 15, RED), (4, -8, 13, TEAL), (13, 5, 14, BRASS), (-4, 7, 14, BLUE), (-15, 8, 10, GLOW))):
        egg(x + dx, FLOOR + 18 + k % 2 * 2, 96 + dz, d, d, d, c)
        can(x + dx, FLOOR + 18 + k % 2 * 2 + d / 2, 96 + dz, 3, 2, BRASS)
    # стопка книг: одна раскрыта сверху
    x = s * 232
    for k, (w, d, h, c, t) in enumerate(((50, 38, 9, TEAL, 7), (46, 34, 11, RED, -8), (42, 32, 8, PLUM, 12), (44, 34, 10, (178, 112, 66), -3))):
        y = FLOOR + (4.5, 14.5, 24, 33)[k]
        box(x, y, -92, w, h, d, c, turn=(0, t, 0))
        box(x - s * 1.4, y, -92, w, h - 2.6, d - 2, CREAM, turn=(0, t, 0))
    for t in (-1, 1):
        box(x + t * 11, FLOOR + 40, -92, 22, 2.6, 28, CREAM, turn=(0, 0, t * 12))
        box(x + t * 11, FLOOR + 38.4, -92, 23.4, 1, 30, BLUE, turn=(0, 0, t * 12))

# Картины в рамах у стены
for x, w, h, c, t in ((-92, 48, 58, BLUE, 5), (98, 56, 44, TEAL, -6)):
    box(x, 14, BACK + 14, w, h, 4, BRASS, "Wood", (-10, 0, t))
    box(x, 14, BACK + 16.4, w - 10, h - 10, 3, c, turn=(-10, 0, t))
    egg(x - 6, 8, BACK + 18.5, w * 0.5, h * 0.3, 2, PALE, turn=(-10, 0, t))
    egg(x + 9, 24, BACK + 16.5, 8, 8, 2, GLOW, turn=(-10, 0, t))

# Спереди низкое: коврик, рассыпанные пуговицы, карандаш, катушка на боку
can(0, FLOOR + 0.6, 164, 150, 1, (120, 66, 74), "Fabric")
can(0, FLOOR + 0.9, 164, 126, 1, (150, 98, 86), "Fabric")
can(0, FLOOR + 1.2, 164, 60, 1, (120, 66, 74), "Fabric")
for x, z, d, c in ((-52, 138, 15, TEAL), (-34, 150, 11, GLOW), (44, 142, 14, RED), (62, 158, 10, BLUE), (18, 176, 12, CREAM)):
    can(x, FLOOR + 2.4, z, d, 2.4, c)
    can(x, FLOOR + 3, z, d * 0.72, 2, tuple(int(v * 0.8) for v in c))
    for a in range(4):
        can(x + math.cos(a * math.pi / 2) * d * 0.13, FLOOR + 3.4, z + math.sin(a * math.pi / 2) * d * 0.13, d * 0.12, 1.6, DARK)
add("Cylinder", -92, FLOOR + 5, 150, 60, 7, 7, (226, 178, 70), "SmoothPlastic", (0, 24, 0))
add("Cylinder", -62.8, FLOOR + 5, 137, 4, 7.2, 7.2, RED, "SmoothPlastic", (0, 24, 0))
for dx, d, c in ((-13, 26, PALE), (0, 20, TEAL), (13, 26, PALE)):
    add("Cylinder", 104 + dx, FLOOR + 13, 146, 4 if d == 26 else 22, d, d, c, "SmoothPlastic", (0, 0, 0))


def num(v):
    return repr(round(v, 2)).removesuffix(".0")


with open(OUT, "w") as f:
    f.write("-- Собрано программой maps/attic/room.py. Руками не менять.\n")
    f.write("-- форма, x, y, z, размер x, y, z, цвет r, g, b, материал, поворот x, y, z в градусах\nreturn {\n")
    for r in rows:
        f.write("\t{ " + ", ".join(f'"{v}"' if isinstance(v, str) else num(v) for v in r) + " },\n")
    f.write("}\n")
print("деталей:", len(rows))
