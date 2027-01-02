--!native
-- Волны Герстнера с отражением Френеля (klarik9107): моря, реки и пруды стали живой сеткой из точек.
-- Формулы в src/shared/Gerstner.luau, сетки в Ocean.luau. Своих шейдеров Roblox не даёт, поэтому цвет каждой точки считаем здесь.
-- Сетка: EditableMesh. В опубликованной игре он работает, только если владелец включил «Allow Mesh / Image APIs».
-- Не включил: море рисуем наклонными плитками, реки остаются прежними. Ничего твёрдого, езду не меняет.
local AssetService = game:GetService("AssetService") :: any
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level")) :: any
local Ocean = require(Shared:WaitForChild("Ocean"))
local Gerstner = require(Shared:WaitForChild("Gerstner"))
local Scatter = require(Shared:WaitForChild("Scatter"))
local Pace = require(Shared:WaitForChild("Pace"))
local Eye = require(script.Parent:WaitForChild("Eye"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local V, rgb = Vector3.new, Color3.new
local HIGH = 3 -- выше и ниже этого точки не ходят: размер сетки всегда один
local NEAR = 85
local TILE, TCOLS, TROWS = 14, 12, 8 -- запасной вид моря

type View = { patch: Ocean.Patch, sea: boolean, mesh: any, part: BasePart?, v: { number }, n: { number }, c: { number }, x: number, z: number, wait: number }
local folder = Instance.new("Folder")
folder.Name = "OceanView"
local views: { View } = {}
local tiles: { Part } = {}
local id, ticket, turnOf, skyAt = "", 0, 0, -1
local meshes = true -- можно ли менять сетки
local pace, weak = Pace.new(), false
local deep, sky, bright, sunColor = { 0.1, 0.4, 0.6 }, { 0.6, 0.8, 1 }, { 1, 1, 1 }, { 1, 1, 1 }
local sx, sy, sz = 0, 1, 0
local shoal, open, body = { 0.4, 0.7, 0.8 }, { 0.2, 0.5, 0.7 }, { 0, 0, 0 } -- цвет у берега, цвет моря вдали и цвет воды в этой точке

local function make(patch: Ocean.Patch, sea: boolean): View?
	local view: View = { patch = patch, sea = sea, mesh = nil, part = nil, v = {}, n = {}, c = {}, x = patch.x, z = patch.z, wait = 0 }
	local ok, why = pcall(function()
		local mesh = assert(AssetService:CreateEditableMesh(), "no mesh memory")
		view.mesh = mesh
		for i, p in patch.points do
			view.v[i] = mesh:AddVertex(V(p.x - patch.x, 0, p.z - patch.z))
			view.n[i] = mesh:AddNormal(V(0, 1, 0))
			view.c[i] = mesh:AddColor(rgb(1, 1, 1), 1)
		end
		for _, f in patch.faces do
			local face = mesh:AddTriangle(view.v[f[1]], view.v[f[2]], view.v[f[3]])
			mesh:SetFaceNormals(face, { view.n[f[1]], view.n[f[2]], view.n[f[3]] })
			mesh:SetFaceColors(face, { view.c[f[1]], view.c[f[2]], view.c[f[3]] })
		end
		for _, side in { -1, 1 } do -- две крошки в углах держат размер, волны его не меняют
			local x, z = patch.w / 2 * side, patch.d / 2 * side
			mesh:AddTriangle(mesh:AddVertex(V(x, HIGH * side, z)), mesh:AddVertex(V(x, HIGH * side, z - 0.01 * side)), mesh:AddVertex(V(x - 0.01 * side, HIGH * side, z)))
		end
		-- Обычная сетка занимает место как самая большая, «постоянного размера» ровно своё: остаётся деревьям (MeshForge).
		local small = assert(AssetService:CreateEditableMeshAsync((Content :: any).fromObject(mesh), { FixedSize = true }), "no mesh memory")
		mesh:Destroy()
		mesh, view.mesh = small, small
		local part = AssetService:CreateMeshPartAsync((Content :: any).fromObject(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box })
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Material, part.Reflectance = Enum.Material.SmoothPlastic, 0.06
		part.Name = if sea then "Sea" else "Water"
		view.part = part
	end)
	if ok then
		return view
	end
	if view.mesh then
		pcall(view.mesh.Destroy, view.mesh)
	end
	meshes = false
	warn(`OceanView: no meshes: {why}`)
	return nil
end

local function wipe()
	ticket += 1
	folder:ClearAllChildren()
	for _, view in views do
		view.mesh:Destroy()
	end
	table.clear(views)
	table.clear(tiles)
	world:SetAttribute("Waves", nil)
end

local function build()
	wipe()
	local mine = ticket
	id = Level.id
	skyAt = -1
	local jobs = {}
	if Ocean.seas[id] then
		table.insert(jobs, { Ocean.net(), true })
	end
	for _, patch in Ocean.patches(id) do
		table.insert(jobs, { patch, false })
	end
	for _, job in jobs :: { any } do
		if not meshes then
			break
		end
		local view = make(job[1], job[2])
		if mine ~= ticket then -- пока строили, карта сменилась
			if view then
				view.mesh:Destroy();
				(view.part :: BasePart):Destroy()
			end
			return
		end
		if view then
			(view.part :: BasePart).Parent = folder
			table.insert(views, view)
		end
	end
	if meshes then
		world:SetAttribute("Waves", if #views > 0 then true else nil)
	elseif Ocean.seas[id] then
		for i = 1, TCOLS * TROWS do
			local p = Instance.new("Part")
			p.Size = V(TILE * 1.12, 0.3, TILE * 1.12)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material, p.Reflectance, p.Name = Enum.Material.SmoothPlastic, 0.06, "Tile"
			p.Parent = folder
			tiles[i] = p
		end
	end
end

-- Небо в отражении берём из расчёта рассеивания, поэтому на закате вода рыжеет вместе с ним.
local function paint()
	local hour = Lighting.ClockTime
	if math.abs(hour - skyAt) < 0.05 then
		return
	end
	skyAt = hour
	local own = Ocean.deep[id]
	deep = own or deep
	shoal = Ocean.shoal[id] or deep
	open = Ocean.open[id] or shoal
	if Scatter.open[id] then
		local air = Scatter.air(hour)
		for c = 1, 3 do
			sky[c] = math.clamp(0.3 + air.near[c] * 0.45 + air.top[c] * 0.5, 0, 1)
			sunColor[c] = air.light[c]
		end
		sx, sy, sz = Scatter.sun(hour)
		sy = math.max(sy, 0.25)
	else
		sky, sunColor = table.clone(Ocean.sky[id] or { 0.6, 0.7, 0.95 }), { 0.8, 0.8, 1 }
		sx, sy, sz = 0.3, 0.8, -0.5
	end
	local m = math.sqrt(sx * sx + sy * sy + sz * sz)
	sx, sy, sz = sx / m, sy / m, sz / m
	-- Цвет точки умножается на цвет детали, поэтому деталь красим в самый светлый цвет воды.
	for c = 1, 3 do
		bright[c] = math.max(deep[c], shoal[c], open[c], sky[c], 0.05)
	end
	for _, view in views do
		(view.part :: BasePart).Color = rgb(bright[1], bright[2], bright[3])
	end
end

-- Цвет точки: чем сильнее вскользь смотрим, тем больше неба и меньше глубины.
local function look(nx: number, ny: number, nz: number, x: number, y: number, z: number, crest: number, foam: number, bank: number, edge: number, ex: number, ey: number, ez: number): (number, number, number)
	local vx, vy, vz = ex - x, ey - y, ez - z
	local m = math.max(math.sqrt(vx * vx + vy * vy + vz * vz), 1e-3)
	vx, vy, vz = vx / m, vy / m, vz / m
	-- Мелкой ряби между точками нет, поэтому наклон для цвета берём сильнее настоящего.
	local bx, by, bz = nx * 2.4, ny, nz * 2.4
	local b = math.sqrt(bx * bx + by * by + bz * bz)
	bx, by, bz = bx / b, by / b, bz / b
	local f = Gerstner.fresnel(bx * vx + by * vy + bz * vz)
	for c = 1, 3 do -- у берега мелко и светло, дальше глубина
		local own = shoal[c] + (deep[c] - shoal[c]) * bank
		body[c] = open[c] + (own - open[c]) * edge
	end
	return Gerstner.shade(body, sky, sunColor, f * bank * edge, Gerstner.glint(bx, by, bz, vx, vy, vz, sx, sy, sz) * bank * edge, crest, foam)
end

local function wave(view: View, t: number, eye: Vector3, half: number)
	local patch, mesh = view.patch, view.mesh
	local base = if view.sea then Ocean.seas[id].base else patch.y
	local rise = if view.sea then Ocean.seas[id].rise else Ocean.rise[id] or 0
	local ex, ey, ez = eye.X, eye.Y, eye.Z
	local b1, b2, b3 = bright[1], bright[2], bright[3]
	local foam = if view.sea then 0.8 else 0.25
	for i, p in patch.points do
		local lx, lz = p.x - patch.x, p.z - patch.z
		local x, z, bank = view.x + lx, view.z + lz, p.bank
		local shore, edge = bank, 1
		if view.sea then
			shore, edge = Ocean.bank(id, half, x, z), bank
			bank *= shore
		end
		if bank <= 0 and view.sea and math.max(math.abs(x), math.abs(z)) < half then
			mesh:SetPosition(view.v[i], V(lx, -1, lz)) -- под островом моря не видно
			continue
		end
		local dx, dy, dz, nx, ny, nz, crest = Ocean.move(view.sea, rise, bank, x, z, t)
		mesh:SetPosition(view.v[i], V(lx + dx * p.bank, dy, lz + dz * p.bank))
		mesh:SetNormal(view.n[i], V(nx, ny, nz).Unit)
		local r, g, b = look(nx, ny, nz, x, base + dy, z, crest, foam, shore, edge, ex, ey, ez)
		mesh:SetColor(view.c[i], rgb(math.min(r / b1, 1), math.min(g / b2, 1), math.min(b / b3, 1)))
	end
end

local function float(t: number, eye: Vector3, ax: number, az: number, half: number)
	local base, rise = Ocean.seas[id].base, Ocean.seas[id].rise
	local cx, cz = math.round(ax / TILE), math.round(az / TILE)
	for i, p in tiles do
		local x, z = (cx + (i - 1) % TCOLS - TCOLS // 2) * TILE, (cz + (i - 1) // TCOLS - TROWS // 2) * TILE
		local bank = Ocean.bank(id, half, x, z)
		local hide = if math.max(math.abs(x), math.abs(z)) < half - TILE then 1 else 0
		if p.Transparency ~= hide then
			p.Transparency = hide
		end
		if hide == 0 then
			local _, dy, _, nx, ny, nz, crest = Ocean.move(true, rise, bank, x, z, t)
			local r, g, b = look(nx, ny, nz, x, base + dy, z, crest, 0.5, bank, 1, eye.X, eye.Y, eye.Z)
			p.Color = rgb(r, g, b)
			p.CFrame = CFrame.new(x, base + dy - 0.14, z) * CFrame.Angles(nz * rise, 0, -nx * rise)
		end
	end
end

RunService.RenderStepped:Connect(function(dt)
	weak = Pace.feed(pace, dt)
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		folder.Parent = nil
		return
	end
	if id ~= Level.id then
		id = Level.id
		task.spawn(build)
	end
	if #views == 0 and #tiles == 0 then
		folder.Parent = nil
		return
	end
	folder.Parent = workspace
	paint()
	local cam = workspace.CurrentCamera.CFrame
	local eye, at = cam.Position, cam.Position
	if cam.LookVector.Y < -0.1 then
		at += cam.LookVector * (at.Y / -cam.LookVector.Y)
	end
	if math.abs(at.X) > 300 or math.abs(at.Z) > 300 then
		return -- сцена с персонажем
	end
	turnOf += 1
	local t, half = os.clock(), Level.size / 2
	-- Каждую сетку считаем раз в два кадра, на слабом телефоне раз в пять.
	local every = if weak then 5 else 2
	for n, view in views do
		if (turnOf + n) % every ~= 0 then
			continue
		end
		local part, patch = view.part :: BasePart, view.patch
		if view.sea then
			local S = Ocean.CELL
			view.x, view.z = math.round(at.X / S) * S, math.round(at.Z / S) * S
			local show = half - math.max(math.abs(at.X), math.abs(at.Z)) < NEAR
			part.Transparency = if show then 0 else 1
			if show then
				wave(view, t, eye, half)
				part.CFrame = CFrame.new(view.x, Ocean.seas[id].base, view.z)
			end
		else
			local far = math.max(math.abs(at.X - patch.x) - patch.w / 2, math.abs(at.Z - patch.z) - patch.d / 2)
			if view.wait == 0 or far < NEAR and Eye.sees(patch.x, patch.y, patch.z, math.max(patch.w, patch.d) * 0.75) then
				view.wait = 1
				wave(view, t, eye, half)
				part.CFrame = CFrame.new(patch.x, patch.y, patch.z)
			end
		end
	end
	if #tiles > 0 and turnOf % every == 0 and half - math.max(math.abs(at.X), math.abs(at.Z)) < NEAR then
		float(t, eye, at.X, at.Z, half)
	end
end)
