"""«Аул над облаками» (klarik9107): по списку террас и дорог считает край обрыва.
Запуск из папки проекта: python3 maps/aul/edge.py (нужен numpy). Пишет src/shared/AulEdge.luau.
rocks: круги, которыми закрыта пропасть (в игре это стены), edge: точки края, по ним стоят камни и обрыв."""
import math
import os

import numpy as np

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../src/shared/AulEdge.luau")
# Террасы: x от, x до, z от, z до, радиус углов
AREAS = [(-66, 64, 43, 95, 17), (-95, -26, -84, -29, 20), (26, 94, -84, -29, 18), (-28, 29, -7, 36, 13), (-94, -55, -12, 32, 15)]
# Дороги и мосты: ширина, точки, и мост ли это
LANES = [
    (15, [(-32, -55), (-14, -58.5), (0, -59.5), (14, -58.5), (32, -55)], "bridge"),
    (15, [(26, 2), (36, -5), (43, -16), (48, -32)], "road"),
    (14, [(-60, 13), (-42, 16), (-24, 12)], "bridge"),
    (16, [(-52, 50), (-62, 42), (-73, 36), (-78, 26)], "road"),
    (16, [(-68, -8), (-79, -19), (-72, -34)], "road"),
    (16, [(51, 50), (70, 38), (84, 24), (87, 8), (79, -10), (80, -34)], "road"),
    (17, [(12, 48), (7, 40), (2, 30)], "road"),
]


def sdf(x, z):  # меньше нуля на дороге, больше нуля над пропастью
    best = np.full(np.shape(x), 1e9)
    for a, b, c, d, r in AREAS:
        qx = np.abs(x - (a + b) / 2) - (b - a) / 2 + r
        qz = np.abs(z - (c + d) / 2) - (d - c) / 2 + r
        best = np.minimum(best, np.hypot(np.maximum(qx, 0), np.maximum(qz, 0)) + np.minimum(np.maximum(qx, qz), 0) - r)
    for w, pts, _ in LANES:
        for (px, pz), (qx, qz) in zip(pts, pts[1:]):
            dx, dz = qx - px, qz - pz
            t = np.clip(((x - px) * dx + (z - pz) * dz) / (dx * dx + dz * dz), 0, 1)
            best = np.minimum(best, np.hypot(x - px - dx * t, z - pz - dz * t) - w / 2)
    return best


def rocks():
    line = np.arange(-106, 106.1, 1.0)
    X, Z = np.meshgrid(line, line)
    D = sdf(X, Z)
    todo = (D > 0) & (np.abs(X) < 104) & (np.abs(Z) < 104)
    # Кандидаты: круг, который касается дороги, но не заходит на неё
    cx, cz = X[D > 0.4], Z[D > 0.4]
    cr = np.minimum(D[D > 0.4], 22)
    out = []
    px, pz = X[todo], Z[todo]
    left = np.ones(len(px), bool)
    gain = None
    while True:
        # жадно: круг, который закрывает больше всего ещё не закрытых клеток
        best, pick = 0, None
        tx, tz = px[left], pz[left]
        if gain is None:
            gain = np.full(len(cx), 1e9)
        for i in np.argsort(-gain):
            if gain[i] <= best:
                break
            gain[i] = np.count_nonzero((tx - cx[i]) ** 2 + (tz - cz[i]) ** 2 <= (cr[i] + 0.75) ** 2)
            if gain[i] > best:
                best, pick = gain[i], i
        if pick is None or best < 2:
            break
        out.append((cx[pick], cz[pick], cr[pick]))
        left &= (px - cx[pick]) ** 2 + (pz - cz[pick]) ** 2 > (cr[pick] + 0.75) ** 2
    print("кругов:", len(out), "не закрыто клеток:", int(left.sum()))
    return out


def edge():  # идём по краю и ставим точку через каждые 3 studs
    step, points = 0.25, []
    line = np.arange(-100, 100.1, step)
    X, Z = np.meshgrid(line, line)
    D = sdf(X, Z)
    near = np.argwhere(np.abs(D) < step * 0.75)
    cells = {(int(i), int(j)) for i, j in near}
    while cells:
        i, j = min(cells)
        x, z = line[j], line[i]
        while True:
            for _ in range(3):  # точно на край
                nx = float(sdf(np.array(x + 0.05), np.array(z)) - sdf(np.array(x - 0.05), np.array(z))) / 0.1
                nz = float(sdf(np.array(x), np.array(z + 0.05)) - sdf(np.array(x), np.array(z - 0.05))) / 0.1
                k = max(math.hypot(nx, nz), 1e-6)
                d = float(sdf(np.array(x), np.array(z)))
                x, z = x - nx / k * d, z - nz / k * d
            a = math.atan2(nx, nz)
            points.append((x, z, a))
            gone = {(i, j) for i in range(int((z + 100) / step) - 13, int((z + 100) / step) + 14) for j in range(int((x + 100) / step) - 13, int((x + 100) / step) + 14)
                    if (line[min(max(j, 0), len(line) - 1)] - x) ** 2 + (line[min(max(i, 0), len(line) - 1)] - z) ** 2 < 8.4}
            cells -= gone
            # следующая точка: ближайшая оставшаяся рядом
            near = [(q, p) for p in cells if (q := (line[p[1]] - x) ** 2 + (line[p[0]] - z) ** 2) < 20]
            if not near:
                break
            _, (i, j) = min(near)
            x, z = line[j], line[i]
    print("точек края:", len(points))
    return points


n = lambda v: f"{v:.2f}".rstrip("0").rstrip(".").replace("-0", "0") if abs(v) < 0.005 else f"{v:.2f}".rstrip("0").rstrip(".")
with open(OUT, "w") as f:
    f.write("-- Собрано программой maps/aul/edge.py (klarik9107). Руками не менять.\nreturn {\n\t-- Террасы: x от, x до, z от, z до, радиус углов\n\tareas = {\n")
    f.write("".join("\t\t{ %s },\n" % ", ".join(map(str, a)) for a in AREAS))
    f.write("\t},\n\t-- Дороги: ширина, точки\n\tlanes = {\n")
    for w, pts, kind in LANES:
        f.write('\t\t{ width = %s, kind = "%s", points = { %s } },\n' % (w, kind, ", ".join("{ %s, %s }" % p for p in pts)))
    f.write("\t},\n\t-- Пропасть для столкновений: круги x, z, t\n\trocks = {\n")
    f.write("".join("\t\t{ x = %s, z = %s, r = 0, t = %s },\n" % tuple(map(n, r)) for r in rocks()))
    f.write("\t},\n\t-- Край: x, z, куда смотрит обрыв (радианы)\n\tedge = {\n")
    f.write("".join("\t\t{ %s, %s, %s },\n" % tuple(map(n, p)) for p in edge()))
    f.write("\t},\n}\n")
