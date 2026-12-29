"""Карта «Садовый квартал» для Эхо-Курьеров. Всё собирается кодом, чужих моделей и текстур нет.
Запуск: ~/bpy-env/bin/python maps/garden/build.py   (картинки, garden.glb и map.json лягут рядом)
Оси как в игре: x вправо, z вниз по карте, высота вверх. Размер 204 x 204 studs, как у «Дока 7»."""
import bpy, json, math, os, random, sys
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
QUICK = "--quick" in sys.argv
ONLY = next((a[2:] for a in sys.argv if a in ("--top", "--close", "--side")), None)  # одна картинка вместо двух
random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
walls = []  # твёрдые прямоугольники для Level.luau

# ---------- материалы ----------
def material(name, color, rough=0.85, glow=0.0, noise=0.0, scale=1.0, metal=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    b = n["Principled BSDF"]
    c = tuple((v / 255) ** 2.2 for v in color) + (1,)
    b.inputs["Base Color"].default_value = c
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if glow:
        b.inputs["Emission Color"].default_value = c
        b.inputs["Emission Strength"].default_value = glow
    if noise:
        co = n.new("ShaderNodeTexCoord"); t = n.new("ShaderNodeTexNoise"); r = n.new("ShaderNodeValToRGB")
        t.inputs["Scale"].default_value = scale; t.inputs["Detail"].default_value = 6
        r.color_ramp.elements[0].position, r.color_ramp.elements[1].position = 0.3, 0.7
        r.color_ramp.elements[0].color = tuple(v * (1 - noise) for v in c[:3]) + (1,)
        r.color_ramp.elements[1].color = tuple(min(v * (1 + noise), 1) for v in c[:3]) + (1,)
        l.new(co.outputs["Object"], t.inputs["Vector"]); l.new(t.outputs["Fac"], r.inputs["Fac"])
        l.new(r.outputs["Color"], b.inputs["Base Color"])
    return m

M = {
    "Road": material("Road", (112, 112, 142), 0.7, noise=0.18, scale=0.25),
    "Walk": material("Walk", (186, 186, 208), 0.8, noise=0.1, scale=0.5),
    "Grass": material("Grass", (88, 132, 92), 1, noise=0.35, scale=0.12),
    "Path": material("Path", (150, 134, 140), 1, noise=0.15, scale=0.8),
    "RoofA": material("RoofA", (196, 108, 92), 0.7),
    "RoofB": material("RoofB", (86, 128, 158), 0.7),
    "RoofC": material("RoofC", (214, 166, 96), 0.7),
    "Wall": material("Wall", (214, 204, 200), 0.8),
    "Metal": material("Metal", (112, 122, 148), 0.4, metal=0.5),
    "Dark": material("Dark", (44, 50, 70), 0.6),
    "Orange": material("Orange", (240, 122, 40), 0.5),
    "White": material("White", (228, 232, 240), 0.5),
    "LeafA": material("LeafA", (64, 118, 88), 1, noise=0.4, scale=1.2),
    "LeafB": material("LeafB", (92, 132, 76), 1, noise=0.4, scale=1.2),
    "LeafC": material("LeafC", (150, 96, 130), 1, noise=0.35, scale=1.2),
    "Flowers": material("Flowers", (236, 178, 90), 1, noise=0.5, scale=3),
    "Line": material("Line", (180, 190, 214), 0.8),
    "Water": material("Water", (34, 84, 112), 0.08, noise=0.25, scale=0.3),
    "Lamp_Neon": material("Lamp_Neon", (255, 214, 140), glow=14),
    "Window_Neon": material("Window_Neon", (255, 190, 100), glow=2.5),
    "Green_Neon": material("Green_Neon", (70, 235, 130), glow=4),
    "Core_Neon": material("Core_Neon", (90, 220, 255), glow=7),
}

# ---------- простые формы ----------
def finish(o, mat, bevel=0.0, smooth=False):
    o.data.materials.clear(); o.data.materials.append(M[mat])
    if bevel:
        b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = 2; b.limit_method = "ANGLE"
    if smooth:
        o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons))
    return o

def mesh(verts, faces, mat, bevel=0.0):
    """verts в осях игры: (x, высота, z)."""
    d = bpy.data.meshes.new(mat)
    d.from_pydata([(x, -z, y) for x, y, z in verts], [], faces)
    o = bpy.data.objects.new(mat, d); scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    for ob in bpy.context.selected_objects: ob.select_set(False)
    o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
    return finish(o, mat, bevel)

def prism(points, y0, y1, mat, bevel=0.0):
    n = len(points)
    v = [(x, y0, z) for x, z in points] + [(x, y1, z) for x, z in points]
    f = [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    return mesh(v, f, mat, bevel)

def box(x, z, w, d, y0, y1, mat, bevel=0.0, turn=0.0):
    c, s = math.cos(turn), math.sin(turn)
    p = [(-w/2, -d/2), (w/2, -d/2), (w/2, d/2), (-w/2, d/2)]
    return prism([(x + a*c - b*s, z + a*s + b*c) for a, b in p], y0, y1, mat, bevel)

def disc(x, z, r, y0, y1, mat, n=48, r2=None, bevel=0.0):
    bpy.ops.mesh.primitive_cone_add(vertices=n, radius1=r, radius2=r if r2 is None else r2, depth=y1 - y0, location=(x, -z, (y0 + y1) / 2))
    return finish(bpy.context.object, mat, bevel)

def ball(x, z, y, r, mat, squash=1.0, lump=0.0, detail=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail, radius=r, location=(x, -z, y))
    o = bpy.context.object; o.scale.z = squash
    if lump:
        for v in o.data.vertices: v.co *= 1 + random.uniform(-lump, lump)
    return finish(o, mat, smooth=True)

def cut(o, tool):
    m = o.modifiers.new("cut", "BOOLEAN"); m.operation = "DIFFERENCE"; m.object = tool; m.solver = "EXACT"
    bpy.context.view_layer.objects.active = o
    with bpy.context.temp_override(object=o, active_object=o): bpy.ops.object.modifier_apply(modifier="cut")

lights = []
def light(x, z, y, power, color, size=0.6):
    lights.append({"x": x, "y": round(y, 2), "z": z, "cool": color is COOL})
    d = bpy.data.lights.new("L", "POINT"); d.energy = power * 2.2; d.color = color; d.shadow_soft_size = size
    o = bpy.data.objects.new("L", d); o.location = (x, -z, y); scene.collection.objects.link(o)

WARM, COOL = (1, 0.78, 0.45), (0.45, 0.85, 1)

# ---------- части района ----------
G = 0.12  # высота газона над дорогой: машина ездит и по траве
def solid(x, z, w, d): walls.append({"x": x, "z": z, "w": w, "d": d})

def tree(x, z, r):
    solid(x, z, r * 0.9, r * 0.9)
    leaf = random.choice(["LeafA", "LeafA", "LeafB", "LeafC"])
    disc(x, z, r * 0.16, G, G + r, "Dark", 8)
    ball(x, z, G + r * 1.35, r, leaf, 0.85, 0.06, 3)
    for _ in range(3):
        a = random.uniform(0, 6.28)
        ball(x + math.cos(a) * r * 0.65, z + math.sin(a) * r * 0.65, G + r * random.uniform(0.9, 1.5), r * random.uniform(0.45, 0.6), leaf, 0.85, 0.07, 2)

def hedge(x0, z0, x1, z1, r=0.9):
    n = max(1, int(math.dist((x0, z0), (x1, z1)) / (r * 1.7)))
    for i in range(n + 1):
        k = i / n
        ball(x0 + (x1 - x0) * k, z0 + (z1 - z0) * k, G + r * 0.55, r * random.uniform(0.85, 1.1), "LeafB", 0.8, 0.05, 2)

def lamp(x, z, power=900, h=6):
    disc(x, z, 0.22, G, G + h, "Dark", 8); disc(x, z, 0.7, G, G + 0.4, "Metal", 12)
    ball(x, z, G + h + 0.3, 0.62, "Lamp_Neon", detail=2)
    light(x, z, G + h - 0.9, power, WARM)

def house(x, z, w, d, roof, h=4.2, turn=False):
    """Дом с четырёхскатной крышей, трубами, крыльцом и светом в окнах."""
    solid(x, z, w, d)
    box(x, z, w, d, G, G + h, "Wall", 0.12)
    e, top = 0.7, G + h + min(w, d) * 0.42
    a, b = w / 2 + e, d / 2 + e
    y = G + h - 0.1
    if d > w: r1, r2 = (x, top, z - b + a), (x, top, z + b - a)
    else: r1, r2 = (x - a + b, top, z), (x + a - b, top, z)
    base = [(x - a, y, z - b), (x + a, y, z - b), (x + a, y, z + b), (x - a, y, z + b)]
    f = [(0, 1, 4), (1, 2, 5, 4), (2, 3, 5), (3, 0, 4, 5), (0, 1, 2, 3)] if d > w else [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4), (0, 1, 2, 3)]
    mesh(base + [r1, r2], f, roof, 0.08)
    # конёк и рёбра кровли
    if d > w: box(x, z, 0.5, abs(r2[2] - r1[2]) + 0.4, top - 0.12, top + 0.18, "Metal", 0.05)
    else: box(x, z, abs(r2[0] - r1[0]) + 0.4, 0.5, top - 0.12, top + 0.18, "Metal", 0.05)
    long, off = max(w, d), min(w, d) * 0.22
    for k in (-0.22, 0.2):
        px, pz = (x + off, z + long * k) if d > w else (x + long * k, z + off)
        box(px, pz, 1, 1, top - 2.2, top + 0.7, "Dark", 0.08)
        box(px, pz, 0.55, 0.55, top + 0.7, top + 0.75, "Window_Neon")
    n = int(long / 5)
    for i in range(n):
        k = (i + 0.5) / n - 0.5
        for s in (-1, 1):
            if d > w: box(x + s * w / 2, z + d * k, 0.15, 1.7, G + 1.5, G + 3.1, "Window_Neon")
            else: box(x + w * k, z + s * d / 2, 1.7, 0.15, G + 1.5, G + 3.1, "Window_Neon")

# ---------- земля, кварталы и дороги ----------
box(0, 0, 204, 204, -1, 0, "Road")
for x, z, w, d in ((0, -101, 204, 2), (0, 101, 204, 2), (-101, 0, 2, 204), (101, 0, 2, 204)):
    box(x, z, w, d, 0, 4, "Metal", 0.2); solid(x, z, w, d)
    box(x, z, max(w - 6, 0.5), max(d - 6, 0.5), 4, 4.15, "Green_Neon")
COLS, ROWS = [(-89, -37), (-23, 41), (55, 89)], [(-89, -52), (-38, 18), (32, 89)]
ROUND = (-30, 25); R_ROAD, R_ISLE = 27, 12.5
blocks = []
for zi, (z0, z1) in enumerate(ROWS):
    for xi, (x0, x1) in enumerate(COLS):
        if xi == 1 and zi == 0: blocks += [(-23, -8, z0, z1), (3, 17, z0, z1), (28, 41, z0, z1)]
        else: blocks.append((x0, x1, z0, z1))

def rounded(x0, x1, z0, z1, r):
    p = []
    for cx, cz, a in ((x1 - r, z1 - r, 0), (x0 + r, z1 - r, 90), (x0 + r, z0 + r, 180), (x1 - r, z0 + r, 270)):
        p += [(cx + r * math.cos(math.radians(a + t)), cz + r * math.sin(math.radians(a + t))) for t in range(0, 91, 15)]
    return p

def blob(points, n=10):
    """Плавный замкнутый контур через точки."""
    out, m = [], len(points)
    for i in range(m):
        a, b, c, d = (points[(i + k) % m] for k in (-1, 0, 1, 2))
        for j in range(n):
            t = j / n
            out.append(tuple(0.5 * (2*b[k] + (c[k]-a[k])*t + (2*a[k]-5*b[k]+4*c[k]-d[k])*t*t + (3*b[k]-a[k]-3*c[k]+d[k])*t**3) for k in (0, 1)))
    return out

POND_W = blob([(41.5, 50), (30, 47), (18, 52), (6, 58), (4, 67), (14, 74), (26, 71), (34, 77), (41.5, 74)])
POND_E = blob([(54.5, 50), (64, 46), (76, 52), (82, 62), (76, 73), (66, 78), (54.5, 74)])
for x0, x1, z0, z1 in blocks:
    for inset, y0, y1, mat, r in ((0, -0.5, 0.08, "Walk", 3), (2, 0, G, "Grass", 2)):
        o = prism(rounded(x0 + inset, x1 - inset, z0 + inset, z1 - inset, r), y0, y1, mat)
        if math.hypot(max(x0 - ROUND[0], 0, ROUND[0] - x1), max(z0 - ROUND[1], 0, ROUND[1] - z1)) < R_ROAD + 2:
            t = disc(*ROUND, R_ROAD + inset, -3, 3, "Dark", 96); cut(o, t); bpy.data.objects.remove(t)
        if z0 == 32 and x0 > -37:
            t = prism(POND_W if x0 < 41 else POND_E, -3, 3, "Dark"); cut(o, t); bpy.data.objects.remove(t)
# разметка
def dashes(x0, z0, x1, z1):
    n = int(math.dist((x0, z0), (x1, z1)) / 6)
    for i in range(n):
        k = (i + 0.5) / n; x, z = x0 + (x1 - x0) * k, z0 + (z1 - z0) * k
        if math.dist((x, z), ROUND) > R_ROAD + 1:
            box(x, z, 0.35 if x0 == x1 else 2.4, 2.4 if x0 == x1 else 0.35, 0, 0.04, "Line")
for x in (-95, -30, 48, 95): dashes(x, -94, x, 94)
for z in (-95, -45, 25, 95): dashes(-94, z, 94, z)

# круговая площадь: клумба и светящийся маяк
disc(*ROUND, R_ISLE, 0, 0.5, "Walk", 64, bevel=0.15); disc(*ROUND, R_ISLE - 1.3, 0.5, 0.8, "Grass", 64)
for i in range(54):
    a = i / 54 * 2 * math.pi
    ball(ROUND[0] + math.cos(a) * 9.4, ROUND[1] + math.sin(a) * 9.4, 1.0, random.uniform(0.6, 0.85), "Flowers", 0.7, 0.08)
disc(*ROUND, 4.6, 0.7, 1.6, "Metal", 8, bevel=0.15); disc(*ROUND, 3, 1.6, 4.5, "White", 8, 1.6, 0.1)
ball(*ROUND, 6.6, 2.3, "Core_Neon", detail=3)
for i in range(4):
    a = i * math.pi / 2 + math.pi / 4
    box(ROUND[0] + math.cos(a) * 3.1, ROUND[1] + math.sin(a) * 3.1, 0.6, 0.6, 1.4, 8.4, "Orange", 0.1, a)
light(*ROUND, 12, 9000, COOL, 2)
for i in range(3):  # круг для столкновений из трёх прямоугольников
    w = 2 * R_ISLE * math.cos(math.radians((15, 45, 75)[i])); d = 2 * R_ISLE * math.sin(math.radians((15, 45, 75)[i])); solid(*ROUND, w, d)

# северо-запад: теплицы
for z in (-79, -63):
    solid(-63, z, 40, 10); box(-63, z, 40, 10, G, G + 1.2, "Metal", 0.15)
    pts = [(math.cos(math.radians(a)) * 5, math.sin(math.radians(a)) * 5) for a in range(0, 181, 15)]
    n = len(pts); v = [(-82.5, G + 1.2 + y, z + q) for q, y in pts] + [(-43.5, G + 1.2 + y, z + q) for q, y in pts]
    mesh(v, [tuple(range(n)), tuple(range(n, 2*n))] + [(i, i+1, n+i+1, n+i) for i in range(n-1)], "LeafA")
    for k in range(9):
        x = -82.3 + k * 4.83
        for a in range(0, 180, 20):
            m = math.radians(a + 10); 
            box(x, z + math.cos(m) * 5.1, 0.45, 1.9 * abs(math.sin(m)) + 0.35, G + 1.2 + math.sin(m) * 5.1 - 0.9 * abs(math.cos(m)), G + 1.4 + math.sin(m) * 5.1 + 0.9 * abs(math.cos(m)), "White")
    box(-63, z, 39, 0.5, G + 6.2, G + 6.5, "Window_Neon")
    light(-74, z, 9, 500, WARM); light(-52, z, 9, 500, WARM)
hedge(-85, -71, -41, -71, 0.8)

# север: улица рядных домов
for i, x in enumerate((-15.5, 10, 34.5)):
    house(x, -79, 7.5, 13, ("RoofA", "RoofB", "RoofC")[i]); house(x, -62, 7.5, 13, ("RoofB", "RoofC", "RoofA")[i])
    lamp(x + 4.6, -70.5, 700); hedge(x - 5, -85, x - 5, -57, 0.6)

# северо-восток: станция связи с тарелкой
house(78, -60, 14, 9, "RoofB"); solid(68, -76, 12, 12)
disc(68, -76, 6, G, G + 1.5, "Metal", 8, bevel=0.2); disc(68, -76, 1.4, G + 1.5, G + 6, "White", 12)
bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=7, location=(68, 76, 14))
o = bpy.context.object
import bmesh
bm = bmesh.new(); bm.from_mesh(o.data)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z > -3.2], context="VERTS"); bm.to_mesh(o.data); bm.free()
o.rotation_euler = (0.45, 0.35, 0); finish(o, "White", smooth=True); s = o.modifiers.new("s", "SOLIDIFY"); s.thickness = 0.3
ball(70, -78.5, 12.5, 0.7, "Core_Neon"); light(70, -78.5, 14, 600, COOL)
for x, z in ((82, -80), (84, -73), (62, -60)): tree(x, z, 2.8)
lamp(66, -64, 700)

# запад: коттеджи с дворами
for x, z, w, d, r in ((-76, -27, 15, 9, "RoofC"), (-51, -26, 9, 14, "RoofA"), (-78, -3, 9, 15, "RoofB")):
    house(x, z, w, d, r)
house(-64, 8, 15, 9, "RoofA")
hedge(-85, -13, -68, -13); hedge(-63, -34, -63, -16); lamp(-66, -10, 1000); lamp(-44, -14, 700)
for x, z, r in ((-60, -8, 3.2), (-54, -7, 2.4), (-84, 13, 2.6), (-84, -34, 2.6), (-43, -33, 2.4)): tree(x, z, r)

# центр: парк с дорожками и беседкой
def ribbon(points, width, y, mat):
    p = []
    for i in range(len(points) - 1):
        a, b, c, d = points[max(i-1, 0)], points[i], points[i+1], points[min(i+2, len(points)-1)]
        for j in range(12):
            t = j / 12
            p.append([0.5 * (2*b[k] + (c[k]-a[k])*t + (2*a[k]-5*b[k]+4*c[k]-d[k])*t*t + (3*b[k]-a[k]-3*c[k]+d[k])*t**3) for k in (0, 1)])
    p.append(points[-1]); L, Rr = [], []
    for i, (x, z) in enumerate(p):
        q, r = p[max(i-1, 0)], p[min(i+1, len(p)-1)]; dx, dz = r[0]-q[0], r[1]-q[1]; m = math.hypot(dx, dz) or 1
        L.append((x - dz/m*width/2, y, z + dx/m*width/2)); Rr.append((x + dz/m*width/2, y, z - dx/m*width/2))
    n = len(p); mesh(L + Rr, [(i, i+1, n+i+1, n+i) for i in range(n-1)], mat)
ribbon([(-22.6, -26), (-8, -24), (4, -12), (14, -10), (28, -20), (40.6, -22)], 5, G + 0.05, "Path")
ribbon([(14, -10), (10, 2), (16, 10), (15, 17.6)], 4.5, G + 0.06, "Path")
disc(14, -10, 8, G, G + 0.12, "Path", 40)
solid(14, -10, 7, 7); disc(14, -10, 4.2, G, G + 0.7, "White", 8, bevel=0.1); disc(14, -10, 5, G + 5, G + 7.6, "RoofB", 8, 0.4)
for i in range(8):
    a = (i + 0.5) * math.pi / 4; disc(14 + math.cos(a) * 3.7, -10 + math.sin(a) * 3.7, 0.25, G + 0.6, G + 5.1, "White", 8)
light(14, -10, 4.4, 900, WARM); lamp(-10, -18, 900); lamp(33, -14, 900); lamp(19, 6, 900)
for x, z, r in ((-16, -14, 3.6), (-10, -6, 4.4), (-2, -31, 3.4), (8, -31, 2.8), (20, -30, 4), (34, -31, 3.4), (36, -4, 4.2), (29, 3, 3.2),
                (35, 11, 3.6), (25, 13, 2.6), (3, 9, 3.4), (-2, 1, 2.6), (24, -3, 2.4), (-17, -32, 2.6), (4, -2, 2)): tree(x, z, r)
for k in range(16):
    a = math.radians(-78 + k * 5.2); ball(ROUND[0] + math.cos(a) * 31, ROUND[1] + math.sin(a) * 31, G + 0.6, 1.05, "LeafB", 0.8, 0.06) if ROUND[1] + math.sin(a) * 31 < 14 and ROUND[0] + math.cos(a) * 31 > -20 else None

# восток: мастерская с окнами в крыше
solid(73, -10, 24, 40); box(73, -10, 24, 40, G, G + 7, "Wall", 0.2); box(73, -10, 25, 41, G + 7, G + 7.8, "Metal", 0.25)
for i in range(4):
    z = -24.5 + i * 9.7
    mesh([(63, 8.4, z-3), (83, 8.4, z-3), (83, 8.4, z+3), (63, 8.4, z+3), (63, 11, z-3), (83, 11, z-3)], [(0,1,2,3), (0,1,5,4), (4,5,2,3), (0,4,3), (1,5,2)], "RoofB", 0.08)
    mesh([(64, 9.1, z+2.35), (82, 9.1, z+2.35), (82, 10.8, z-1.55+0.95), (64, 10.8, z-1.55+0.95)], [(0,1,2,3)], "Window_Neon")
box(60.8, -10, 0.4, 9, G, G + 5, "Orange", 0.05); lamp(59, -21, 800); lamp(59, 1, 800)

# юго-запад: посадочная площадка с челноком
PX, PZ = -64, 62
disc(PX, PZ, 21, G, G + 0.06, "Metal", 64); disc(PX, PZ, 18.6, G + 0.06, G + 0.1, "Dark", 64)
for i in range(24):
    a = i * math.pi / 12; box(PX + math.cos(a) * 17.2, PZ + math.sin(a) * 17.2, 2.2, 0.7, G + 0.1, G + 0.16, "Green_Neon", 0, a + math.pi / 2)
solid(PX, PZ, 12, 22)
prism([(PX-3.4, PZ+10), (PX-4, PZ+2), (PX-3.2, PZ-6), (PX-1.2, PZ-11), (PX+1.2, PZ-11), (PX+3.2, PZ-6), (PX+4, PZ+2), (PX+3.4, PZ+10)], G + 1.6, G + 5.4, "White", 0.9)
for s in (-1, 1):
    prism([(PX+s*3, PZ-1), (PX+s*9.5, PZ+7), (PX+s*9.5, PZ+10), (PX+s*3, PZ+8.5)], G + 2.2, G + 3, "Orange", 0.2)
    disc(PX + s * 2, PZ + 9.6, 1.4, G + 5, G + 5.8, "Dark", 20); box(PX + s*2, PZ + 10.6, 2, 1, G + 2.4, G + 4.4, "Core_Neon")
    box(PX + s * 3, PZ + 4, 0.6, 0.6, G + 0.5, G + 2, "Dark")
prism([(PX-1.7, PZ-4), (PX-0.8, PZ-8.4), (PX+0.8, PZ-8.4), (PX+1.7, PZ-4)], G + 5.2, G + 5.9, "Core_Neon", 0.25)
box(PX, PZ + 5, 0.7, 7, G + 5.3, G + 8, "Orange", 0.2)
light(PX, PZ + 14, 5, 700, COOL); lamp(-43, 82, 900); lamp(-84, 41, 900)
for x, z, r in ((-84, 84, 3), (-42, 45, 0), (-83, 36, 0)):
    if r: tree(x, z, r)

# юг: пруд, мост и сад
for p in (POND_W, POND_E): prism(p, -0.9, 0.12, "Water")
for pond, side in ((POND_W, 41), (POND_E, 55)):
    for i in range(0, len(pond), 3):
        x, z = pond[i]
        if abs(x - side) > 3 and random.random() < 0.75: ball(x, z, G, random.uniform(0.5, 1), "Walk", 0.6, 0.12)
box(48, 62, 14.6, 27, 0, 0.12, "Path"); 
for i in range(18): box(48, 49.3 + i * 1.5, 14, 0.16, 0.12, 0.16, "Dark")
for x in (41, 55):
    solid(x, 62, 1.2, 28); box(x, 62, 1.2, 28, 0, 2.2, "White", 0.2); box(x, 62, 0.5, 27, 2.2, 2.35, "Green_Neon")
    for z in (48.5, 75.5): box(x, z, 2, 2, 0, 3.6, "Orange", 0.2); ball(x, z, 4.3, 0.7, "Lamp_Neon"); light(x, z, 5.4, 600, WARM)
solid(23, 62, 34, 20); solid(68, 62, 24, 24)  # вода: заехать нельзя
house(5, 41.5, 14, 9, "RoofC"); house(-14, 78, 9, 13, "RoofB"); lamp(17, 42, 900); lamp(-4, 66, 900); lamp(22, 83, 900); lamp(70, 40, 800); lamp(72, 84, 800)
for x, z, r in ((-16, 62, 3.6), (-6, 58, 2.6), (6, 83, 3.6), (14, 82, 2.6), (32, 84, 3.2), (24, 40, 3.2), (34, 38, 2.6), (62, 38, 2.6), (84, 38, 2.8), (84, 80, 3.2), (62, 84, 2.8), (-17, 48, 0)):
    if r: tree(x, z, r)

# ---------- сборка: одна деталь на материал ----------
dg = bpy.context.evaluated_depsgraph_get()
groups = {}
for o in [o for o in scene.objects if o.type == "MESH"]:
    groups.setdefault(o.data.materials[0].name, []).append(o)
print("деталей", sum(map(len, groups.values())))
total = 0; sizes = {}
for name, objects in groups.items():
    bm = bmesh.new()
    for o in objects:
        d = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); d.transform(o.matrix_world); bm.from_mesh(d); bpy.data.meshes.remove(d)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    d = bpy.data.meshes.new(name); bm.to_mesh(d); bm.free(); d.materials.clear(); d.materials.append(M[name])
    for o in objects: bpy.data.objects.remove(o)
    scene.collection.objects.link(bpy.data.objects.new(name, d)); total += len(d.polygons)
    xs, ys, zs = zip(*((v.co.x, v.co.z, -v.co.y) for v in d.vertices))
    sizes[name] = {"center": [round((min(a) + max(a)) / 2, 4) for a in (xs, ys, zs)], "size": [round(max(a) - min(a), 4) for a in (xs, ys, zs)]}
    print(f"  {name}: {len(d.polygons)} треугольников")
print("всего", total)
if not QUICK and ONLY in (None, "top"):
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "garden.glb"), export_lights=False, export_cameras=False)
    json.dump({"walls": walls, "lights": lights, "parts": sizes}, open(os.path.join(HERE, "map.json"), "w"), indent=1)

# ---------- картинка ----------
w = bpy.data.worlds.new("W"); scene.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.20, 0.21, 0.34, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
sun = bpy.data.lights.new("S", "SUN"); sun.energy = 1.5; sun.color = (0.85, 0.85, 1); sun.angle = 0.1
so = bpy.data.objects.new("S", sun); so.rotation_euler = (0.65, 0.5, 0.3); scene.collection.objects.link(so)
def shoot(name, eye, look, lens, size):
    if "--no-pictures" in sys.argv or (ONLY and not name.startswith(ONLY)): return
    c = bpy.data.objects.new("C", bpy.data.cameras.new("C")); c.data.lens = lens; c.data.clip_end = 2000; scene.collection.objects.link(c)
    c.location = (eye[0], -eye[2], eye[1]); d = Vector((look[0], -look[2], look[1])) - c.location
    c.rotation_euler = d.to_track_quat("-Z", "Y").to_euler(); scene.camera = c
    r = scene.render; r.resolution_x, r.resolution_y = size; r.filepath = os.path.join(HERE, name); r.image_settings.file_format = "JPEG"
    bpy.ops.render.render(write_still=True)
scene.render.engine = "CYCLES"; scene.cycles.samples = 24 if QUICK else 64; scene.cycles.use_denoising = True; scene.cycles.max_bounces = 4
scene.view_settings.view_transform = "AgX"; scene.view_settings.exposure = 0.75
k = 0.5 if QUICK else 1
shoot("top.jpg", (0, 290, 40), (0, 0, 2), 48, (int(1500 * k), int(1500 * k)))
shoot("close.jpg", (-8, 62, 66), (-14, 0, 20), 30, (int(1600 * k), int(1000 * k)))
wide = (int(1400 * k), int(875 * k))
shoot("side_south.jpg", (0, 105, 175), (0, 0, 18), 34, wide)
shoot("side_west.jpg", (-175, 95, 20), (-15, 0, 5), 34, wide)
shoot("side_north.jpg", (0, 95, -180), (0, 0, -20), 34, wide)
shoot("side_east.jpg", (175, 95, 45), (20, 0, 25), 34, wide)
