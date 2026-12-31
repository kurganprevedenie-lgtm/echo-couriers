# Облегчает готовую карту (klarik9107): убирает детали, которых не видно ни с одной стороны.
# Запуск из папки проекта, нужен numpy: python3 maps/slim.py Mine      (папка src/shared/MineParts, числа материалов и форм из MineData)
# Проверить и ничего не писать: python3 maps/slim.py Mine --dry       Запускать после convert.py. Второй запуск подряд почти ничего не меняет.
import os
import re
import sys

import numpy as np

SHARED = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../src/shared/")
FAR = 26  # дальше заслон не ищем: считаем, что деталь видно
NOTE = "-- Лишние детали убраны программой maps/slim.py."


def frames(rows):
    size = np.array([r[4:7] for r in rows], float)
    at = np.array([r[7:10] for r in rows], float)
    turn = np.array([r[10:19] if len(r) > 10 else (1, 0, 0, 0, 1, 0, 0, 0, 1) for r in rows], float).reshape(-1, 3, 3)
    return size, at, turn


def hidden(rows, kind):
    """Номера деталей, от которых ни один луч вверх, вбок и чуть вниз не выходит наружу."""
    size, at, turn = frames(rows)
    # Чем заслоняет: брусок целиком, шар точно, цилиндр вписанным бруском, клин половиной бруска (y / высота <= z / длина).
    inner = {"Block": (1, 1, 1), "Wedge": (1, 1, 1), "Cylinder": (1, 0.7, 0.7), "Ball": (1, 1, 1), "Egg": (1, 1, 1)}
    walls = np.array([i for i, r in enumerate(rows) if kind[r[0]] in inner and r[3] == 0])
    w_half = size[walls] / 2 * np.array([inner[kind[rows[i][0]]] for i in walls])
    w_at, w_turn, w_far = at[walls], turn[walls], np.linalg.norm(size[walls], axis=1) / 2
    w_cut = np.array([kind[rows[i][0]] == "Wedge" for i in walls])
    w_ball = np.array([kind[rows[i][0]] in ("Ball", "Egg") for i in walls])
    ways = np.array([(np.cos(e) * np.cos(a), np.sin(e), np.cos(e) * np.sin(a))
                     for e in np.radians([-12, 2, 16, 34, 56, 80]) for a in np.arange(12) / 12 * 2 * np.pi + e])

    def grid(n):
        k = np.linspace(-0.96, 0.96, n)
        u, v = [g.ravel() for g in np.meshgrid(k, k)]
        return np.concatenate([np.insert(np.stack([u, v], 1), axis, s, axis=1) for axis in range(3) for s in (-1, 1)])

    def slope(n):  # поверхность клина: точки бруска, что выше ската, опускаем на скат
        g = grid(n)
        g[:, 1] = np.minimum(g[:, 1], g[:, 2])
        return g

    def seen(i, spots):
        points = (spots * (size[i] / 2 + 0.02)) @ turn[i].T + at[i]
        near = np.linalg.norm(w_at - at[i], axis=1) < FAR + w_far + np.linalg.norm(size[i]) / 2
        near &= walls != i
        half, place, rot, cut, ball = w_half[near], w_at[near], w_turn[near], w_cut[near], w_ball[near]
        for way in np.array_split(ways, 12):
            from_ = np.einsum("wji,pwj->pwi", rot, points[:, None] - place[None])
            along = np.einsum("wji,dj->dwi", rot, way)
            along = np.where(np.abs(along) < 1e-9, 1e-9, along)
            a = (-half - from_)[None] / along[:, None]
            b = (half - from_)[None] / along[:, None]
            enter, leave = np.minimum(a, b).max(-1), np.maximum(a, b).min(-1)
            # Скат: внутри, пока y / hy - z / hz <= 0.
            over = (from_[..., 1] / half[:, 1] - from_[..., 2] / half[:, 2])[None]
            grow = (along[..., 1] / half[:, 1] - along[..., 2] / half[:, 2])[:, None]
            grow = np.where(np.abs(grow) < 1e-9, 1e-9, grow)
            edge = -over / grow
            enter = np.where(cut & (grow < 0), np.maximum(enter, edge), enter)
            leave = np.where(cut & (grow > 0), np.minimum(leave, edge), leave)
            # Шар: сжимаем его до единичного и решаем квадратное уравнение.
            p, d = (from_ / half)[None], (along / half)[:, None]
            aa, bb, cc = (d * d).sum(-1), (d * p).sum(-1), (p * p).sum(-1) - 1
            deep = bb * bb - aa * cc
            root = np.sqrt(np.maximum(deep, 0))
            enter = np.where(ball, np.where(deep > 0, (-bb - root) / aa, 1e9), enter)
            leave = np.where(ball, np.where(deep > 0, (-bb + root) / aa, -1e9), leave)
            if not ((leave > np.maximum(enter, 0)) & (enter < FAR)).any(-1).all():
                return True
        return False

    look = {True: (slope(2), slope(6)), False: (grid(2), grid(6))}
    return {i for i, r in enumerate(rows) if not any(seen(i, g) for g in look[kind[r[0]] == "Wedge"])}


def main(name, dry):
    folder = f"{SHARED}{name}Parts/"
    data = open(f"{SHARED}{name}Data.luau", encoding="utf-8").read()
    shapes = re.findall(r'"(\w+)"', re.search(r"shapes = \{(.*?)\}", data).group(1))
    files = sorted(os.listdir(folder), key=lambda f: int(re.search(r"\d+", f).group()))
    texts = [open(folder + file, encoding="utf-8").read().split("\n") for file in files]
    where = [(f, n) for f, text in enumerate(texts) for n, line in enumerate(text) if line.startswith("{")]
    rows = [[int(v) if k < 3 else float(v) for k, v in enumerate(texts[f][n].strip("{},").split(","))] for f, n in where]
    lost = {where[i] for i in hidden(rows, dict(enumerate(shapes, 1)))}
    print(f"{name}: было {len(rows)}, не видно {len(lost)}, стало {len(rows) - len(lost)}")
    for f, n in sorted(lost)[:12] if dry else ():
        print("не видно:", texts[f][n])
    for f, file in enumerate(files if lost and not dry else ()):
        text = [line for n, line in enumerate(texts[f]) if (f, n) not in lost]
        if NOTE not in text:
            text.insert(text.index("return {"), NOTE)
        open(folder + file, "w", encoding="utf-8").write("\n".join(text))


main(sys.argv[1], "--dry" in sys.argv)
