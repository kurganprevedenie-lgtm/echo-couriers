-- Набор, из которого слеплены боссы (klarik9107): детали, суставы, броня. Сами боссы в src/shared/Bosses.
-- Босс стоит на y = 0 и смотрит в сторону -Z, правая рука при x > 0. Высота около 25 studs.
-- Деталь попадает в последний открытый сустав (k.group). Сустав крутится вокруг своей точки вместе с дочерними.
local M = Enum.Material
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rad = math.rad
local EYE = { Color3.fromRGB(255, 214, 64), Color3.fromRGB(255, 132, 32), Color3.fromRGB(255, 44, 60) } -- глаза по фазам
local KIND = Color3.fromRGB(96, 240, 150) -- глаза, когда помехи прошли

local BossKit = {}

-- anim: { вид, ось, размах, скорость, сдвиг }. spin крутит, sway качает, bob двигает вверх и вниз, arm поднимает на замахе, jaw открывает рот, look смотрит на игрока.
export type Anim = { any }
export type Group = {
	name: string, parent: Group?, pivot: CFrame, link: CFrame, rest: { Anim }, armor: number?,
	parts: { BasePart }, offsets: { CFrame }, now: CFrame, extra: CFrame, gone: boolean,
}
export type Rig = { model: Model, groups: { Group }, by: { [string]: Group }, eyes: { BasePart }, glow: { BasePart }, list: { BasePart }, frames: { CFrame }, count: number, brows: { any } }

function BossKit.rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

function BossKit.build(name: string, make: (any) -> ()): Rig
	local model = Instance.new("Model")
	model.Name = name
	local rig: Rig = { model = model, groups = {}, by = {}, eyes = {}, glow = {}, list = {}, frames = {}, count = 0, brows = {} }
	local k: any = { M = M, rgb = Color3.fromRGB }
	local current: Group

	-- Новый сустав. parent: имя родителя или nil. armor: в конце какой фазы отлетает.
	function k.group(title: string, parent: string?, x: number, y: number, z: number, rest: { Anim }?, armor: number?)
		local up = if parent then assert(rig.by[parent], "no joint " .. parent) else nil
		local pivot = C(x, y, z)
		current = {
			name = title, parent = up, pivot = pivot, link = if up then up.pivot:Inverse() * pivot else pivot, rest = rest or {}, armor = armor,
			parts = {}, offsets = {}, now = pivot, extra = C(), gone = false,
		}
		assert(not rig.by[title], "joint exists: " .. title)
		rig.by[title] = current
		table.insert(rig.groups, current)
	end
	function k.use(title: string)
		current = assert(rig.by[title], title)
	end

	local function part(shape: string, place: CFrame, size: Vector3, color: Color3, material: Enum.Material?): BasePart
		local p: any = if shape == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
		if shape == "Egg" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		elseif shape == "Cylinder" then
			p.Shape = Enum.PartType.Cylinder
		end
		p.Name = current.name
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.CFrame, p.Color, p.Material = size, place, color, material or M.SmoothPlastic
		p.CastShadow = material ~= M.Neon and size.X + size.Y + size.Z > 5
		p.Parent = model
		table.insert(current.parts, p)
		table.insert(current.offsets, current.pivot:Inverse() * place)
		rig.count += 1
		return p
	end
	local function turned(x, y, z, rx, ry, rz): CFrame
		return C(x, y, z) * A(rad(rx or 0), rad(ry or 0), rad(rz or 0))
	end
	function k.box(x, y, z, sx, sy, sz, color, material, rx, ry, rz)
		return part("Block", turned(x, y, z, rx, ry, rz), V(sx, sy, sz), color, material)
	end
	-- Гранёный кристалл с острой макушкой: x, y, z его основание.
	function k.gem(x, y, z, d, h, color, rx, ry, rz)
		local at = turned(x, y, z, rx, ry, rz)
		local pale = color:Lerp(Color3.fromRGB(255, 255, 255), 0.22)
		for _, tier in { { 0.35, 1, 0.7 }, { 0.78, 0.62, 0.22 }, { 0.94, 0.3, 0.14 } } do
			local place = at * C(0, h * tier[1], 0)
			local wide, tall = d * tier[2], h * tier[3]
			part("Block", place, V(wide, tall, wide), color, M.Glass)
			part("Block", place * A(0, math.pi / 4, 0), V(wide * 0.98, tall * 0.96, wide * 0.98), pale)
		end
	end
	function k.wedge(x, y, z, sx, sy, sz, color, material, rx, ry, rz)
		return part("Wedge", turned(x, y, z, rx, ry, rz), V(sx, sy, sz), color, material)
	end
	function k.egg(x, y, z, sx, sy, sz, color, material, rx, ry, rz)
		return part("Egg", turned(x, y, z, rx, ry, rz), V(sx, sy, sz), color, material)
	end
	function k.ball(x, y, z, d, color, material)
		return part("Egg", C(x, y, z), V(d, d, d), color, material)
	end
	-- Столбик вдоль Y: d толщина, h высота.
	function k.tube(x, y, z, d, h, color, material, rx, ry, rz)
		return part("Cylinder", turned(x, y, z, rx, ry, rz) * A(0, 0, math.pi / 2), V(h, d, d), color, material)
	end
	-- Диск лицом к игроку (вдоль Z).
	function k.disc(x, y, z, d, h, color, material, rx, ry)
		return part("Cylinder", turned(x, y, z, rx, ry, 0) * A(0, math.pi / 2, 0), V(h, d, d), color, material)
	end
	function k.stick(x1, y1, z1, x2, y2, z2, d, color, material)
		local a, b = V(x1, y1, z1), V(x2, y2, z2)
		return part("Cylinder", CFrame.lookAt((a + b) / 2, b) * A(0, math.pi / 2, 0), V((b - a).Magnitude, d, d), color, material)
	end
	function k.both(f: (number) -> ())
		f(-1)
		f(1)
	end
	-- По кругу вокруг оси Y: f(номер, x, z, угол в градусах).
	function k.ring(count: number, radius: number, f: (number, number, number, number) -> (), from: number?)
		for i = 1, count do
			local a = (from or 0) + (i - 1) * 360 / count
			f(i, math.sin(rad(a)) * radius, math.cos(rad(a)) * radius, a)
		end
	end
	-- Рог, хвост или щупальце: точки { x, y, z }, толщина от d0 до d1. colors: один цвет или два полосами.
	function k.horn(points: { { number } }, d0: number, d1: number, color: Color3, material, second: Color3?)
		local n = #points
		for i = 1, n - 1 do
			local d = d0 + (d1 - d0) * (i - 1) / math.max(n - 2, 1)
			local a, b = points[i], points[i + 1]
			local paint = if second and i % 2 == 0 then second else color
			k.stick(a[1], a[2], a[3], b[1], b[2], b[3], d, paint, material)
			if i > 1 then
				k.ball(a[1], a[2], a[3], d * 1.04, paint, material)
			end
		end
		local tip = points[n]
		k.ball(tip[1], tip[2], tip[3], d1 * 1.02, if second and n % 2 == 1 then second else color, material)
	end
	-- Обруч из n отрезков вокруг Y (или лицом к игроку, если face).
	function k.hoop(x, y, z, radius, d, color, material, count: number?, face: boolean?)
		local n = count or 14
		for i = 1, n do
			local a, b = (i - 1) * 2 * math.pi / n, i * 2 * math.pi / n
			local ax, ay, bx, by = math.cos(a) * radius, math.sin(a) * radius, math.cos(b) * radius, math.sin(b) * radius
			if face then
				k.stick(x + ax, y + ay, z, x + bx, y + by, z, d, color, material)
			else
				k.stick(x + ax, y, z + ay, x + bx, y, z + by, d, color, material)
			end
		end
	end
	-- Злой, но милый глаз. По фазам радужка меняет цвет. brow: цвет брови, tilt: наклон брови.
	function k.eye(x, y, z, size, side, brow: Color3?, tilt: number?)
		k.egg(x, y, z, size, size * 1.12, size * 0.5, Color3.fromRGB(250, 250, 255))
		table.insert(rig.eyes, k.egg(x - side * size * 0.06, y - size * 0.04, z - size * 0.2, size * 0.66, size * 0.76, size * 0.24, EYE[1], M.Neon))
		k.egg(x - side * size * 0.08, y - size * 0.05, z - size * 0.29, size * 0.34, size * 0.46, size * 0.16, Color3.fromRGB(28, 24, 40))
		k.ball(x - side * size * 0.08 + size * 0.12, y + size * 0.14, z - size * 0.35, size * 0.15, Color3.fromRGB(255, 255, 255), M.Neon)
		if brow then
			k.box(x, y + size * 0.62, z - size * 0.14, size * 1.25, size * 0.3, size * 0.42, brow, nil, 0, 0, side * (tilt or 20))
			-- добрая бровь: выше и домиком, встаёт на место, когда помехи прошли
			table.insert(rig.brows, { group = current, index = #current.offsets, kind = current.pivot:Inverse() * turned(x, y + size * 0.86, z - size * 0.14, 0, 0, -side * 14) })
		end
	end
	-- Светящаяся деталь: в ярости горит ярче, у доброго босса зеленеет.
	function k.lamp(p: BasePart): BasePart
		table.insert(rig.glow, p)
		return p
	end
	-- Зубы дугой: count штук шириной wide, вниз (dir -1) или вверх (dir 1).
	function k.teeth(count, wide, y, z, size, dir, color, bend: number?)
		for i = 1, count do
			local u = if count == 1 then 0 else (i - 1) / (count - 1) * 2 - 1
			k.egg(u * wide / 2, y + dir * size * 0.3, z + (bend or 0) * u * u, size * 0.7, size * (1.35 - math.abs(u) * 0.35), size * 0.6, color or Color3.fromRGB(255, 250, 235))
		end
	end
	make(k)
	return rig
end

-- Куда встаёт каждый сустав. state: t, jaw 0..1, wind 0..1 (замах), look (поворот головы), dizzy 0..1, happy 0..1, tense 0..1 (дрожь).
export type State = { t: number, jaw: number, wind: number, look: number, nod: number, dizzy: number, happy: number, tense: number, speed: number }
local AXIS = {
	x = function(a) return A(a, 0, 0) end,
	y = function(a) return A(0, a, 0) end,
	z = function(a) return A(0, 0, a) end,
}
local sin = math.sin
function BossKit.pose(rig: Rig, root: CFrame, s: State)
	table.clear(rig.list)
	table.clear(rig.frames)
	for _, g in rig.groups do
		local turn = C()
		for _, rest in g.rest do
			local kind, axis, amount, speed, shift = rest[1], rest[2], rest[3] or 0, rest[4] or 1, rest[5] or 0
			if kind == "spin" then
				turn *= AXIS[axis](s.t * amount * s.speed)
			elseif kind == "sway" then
				turn *= AXIS[axis](sin(s.t * speed * s.speed + shift) * amount * (1 + s.happy * 0.8))
			elseif kind == "bob" then
				turn *= C(0, sin(s.t * (axis :: any) * s.speed + shift) * amount, 0)
			elseif kind == "arm" then -- amount: на сколько поднимает, speed: сторона
				turn *= A(-s.wind * amount - s.happy * (1.9 + sin(s.t * 9 + speed) * 0.35), 0, speed * (0.06 * sin(s.t * 1.7) + s.happy * 0.5 + s.dizzy * 0.3))
			elseif kind == "jaw" then
				turn *= A(-(s.jaw + s.happy * (0.3 + 0.2 * sin(s.t * 8))) * amount, 0, 0)
			elseif kind == "look" then
				turn *= A(s.nod + sin(s.t * 1.3) * 0.03, s.look, 0) * A(sin(s.t * 5) * 0.22 * s.dizzy, 0, sin(s.t * 4) * 0.3 * s.dizzy)
			elseif kind == "beat" then -- сердце: сустав ходит вперёд и назад
				turn *= C(0, 0, -math.max(sin(s.t * 6 * s.speed), 0) * amount)
			end
		end
		local parent = g.parent
		g.now = (if parent then parent.now else root) * g.link * g.extra * turn
		if not g.gone then
			for i, p in g.parts do
				table.insert(rig.list, p)
				table.insert(rig.frames, g.now * g.offsets[i])
			end
		end
	end
	workspace:BulkMoveTo(rig.list, rig.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Глаза и огоньки: фаза 1..3 или 0, когда помехи прошли.
function BossKit.mood(rig: Rig, phase: number)
	local color = if phase == 0 then KIND else EYE[phase]
	for _, p in rig.eyes do
		p.Color = color
	end
	if phase == 0 then
		for _, b in rig.brows do
			b.group.offsets[b.index] = b.kind
		end
		for _, p in rig.glow do
			p.Color = KIND
		end
	end
end

-- Суставы брони этой фазы вместе со всеми дочерними.
function BossKit.armor(rig: Rig, phase: number): { Group }
	local list, taken = {}, {}
	for _, g in rig.groups do
		if not g.gone and (g.armor == phase or (g.parent and taken[g.parent])) then
			taken[g] = true
			table.insert(list, g)
		end
	end
	return list
end

-- Маленькая копия босса: всё меньше в k раз.
function BossKit.shrink(rig: Rig, k: number)
	local function near(place: CFrame): CFrame
		return place - place.Position * (1 - k)
	end
	for _, g in rig.groups do
		g.pivot, g.link = near(g.pivot), near(g.link)
		for i, p in g.parts do
			p.Size *= k
			g.offsets[i] = near(g.offsets[i])
		end
		local rest = {}
		for i, anim in g.rest do
			rest[i] = table.clone(anim)
			if anim[1] == "bob" or anim[1] == "beat" then -- эти двигают, а не крутят
				rest[i][3] = (anim[3] or 0) * k
			end
		end
		g.rest = rest
	end
	for _, b in rig.brows do
		b.kind = near(b.kind)
	end
end

function BossKit.get(id: string): Rig
	local make = require(script.Parent:WaitForChild("Bosses"):WaitForChild(id)) :: any
	return BossKit.build("Boss_" .. id, make)
end

return BossKit
