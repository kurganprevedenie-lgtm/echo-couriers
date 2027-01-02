-- Кузница сеток (klarik9107): превращает формулы Flora и Fauna в MeshPart. Каждую форму делает один раз, дальше раздаёт копии: их Roblox рисует разом.
-- Работает через EditableMesh. В опубликованной игре владелец включает «Allow Mesh / Image APIs», иначе take вернёт nil и останутся прежние детали.
local AssetService = game:GetService("AssetService") :: any
local Level = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Level")) :: any
local V = Vector3.new
local Forge = { off = false, made = 0, faces = 0 }
-- Roblox даёт на все сетки игры около 110 тысяч треугольников. Держимся ниже: запас нужен морю и на время сборки.
-- Сетка «постоянного размера» занимает столько, сколько в ней есть, обычная всегда как самая большая. Поэтому готовую сжимаем.
Forge.LIMIT = 88000
Forge.RICH = 0.62 -- самым подробным формам не больше этой доли: простые нужны всем

local SLICE = 0.004 -- секунд за кадр
local done: { [string]: { part: MeshPart, mid: Vector3, mesh: any, faces: number, stay: boolean, refs: number, map: string } | false } = {}
local queue: { { key: string, make: (() -> ()) -> any, dress: ((MeshPart) -> ())?, stay: boolean, rich: boolean, glow: number, map: string } } = {}
local full: { [string]: number } = {} -- когда не хватило места: через десять секунд можно спросить снова
local asked: { [string]: boolean } = {}
local since, busy = 0, false

local function rest()
	if os.clock() - since > SLICE then
		task.wait()
		since = os.clock()
	end
end

local function cast(m: any, glow: number): (MeshPart, Vector3, any)
	local v, n, c, f = m.v, m.n, m.c, m.f
	local low, high = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
	for i = 1, #v, 3 do
		local p = V(v[i], v[i + 1], v[i + 2])
		low, high = low:Min(p), high:Max(p)
	end
	local mid = (low + high) / 2
	local mesh = assert(AssetService:CreateEditableMesh(), "no mesh memory")
	local ok, part = pcall(function()
		local vs, ns, cs = table.create(#v // 3), table.create(#v // 3), table.create(#v // 3)
		for i = 1, #v, 3 do
			local k = (i + 2) // 3
			vs[k] = mesh:AddVertex(V(v[i], v[i + 1], v[i + 2]) - mid)
			ns[k] = mesh:AddNormal(V(n[i], n[i + 1], n[i + 2]))
			cs[k] = mesh:AddColor(Color3.new(c[i] ^ glow, c[i + 1] ^ glow, c[i + 2] ^ glow), 1)
			if k % 60 == 0 then rest() end
		end
		for i = 1, #f, 3 do
			local a, b, d = f[i], f[i + 1], f[i + 2]
			local face = mesh:AddTriangle(vs[a], vs[b], vs[d])
			mesh:SetFaceNormals(face, { ns[a], ns[b], ns[d] })
			mesh:SetFaceColors(face, { cs[a], cs[b], cs[d] })
			if i % 180 == 1 then rest() end
		end
		local small = assert(AssetService:CreateEditableMeshAsync((Content :: any).fromObject(mesh), { FixedSize = true }), "no mesh memory")
		mesh:Destroy()
		mesh = small
		return AssetService:CreateMeshPartAsync((Content :: any).fromObject(small), { CollisionFidelity = Enum.CollisionFidelity.Box })
	end)
	if not ok then
		pcall(mesh.Destroy, mesh)
		error(part, 0)
	end
	Forge.made += 1
	Forge.faces += #f // 3
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1)
	return part, mid, mesh
end

local function toss(key: string)
	local d = done[key]
	if d then
		Forge.faces -= d.faces
		d.part:Destroy()
		d.mesh:Destroy()
	end
	done[key], asked[key] = nil, nil
end

local function work()
	busy = true
	since = os.clock()
	while #queue > 0 and not Forge.off do
		local job = table.remove(queue, 1) :: any
		local ok, why = pcall(function()
			local data = job.make(rest)
			local faces = #data.f // 3
			local limit = Forge.LIMIT * (if job.rich then Forge.RICH else 1)
			if Forge.faces + faces > limit then -- убираем формы, которых сейчас нигде нет
				for key, d in table.clone(done) do
					if d and d.refs <= 0 and not d.stay and Forge.faces + faces > limit then
						toss(key)
					end
				end
			end
			if Forge.faces + faces > limit then
				error("full", 0)
			end
			local part, mid, mesh = cast(data, job.glow)
			if job.dress then job.dress(part) end
			if asked[job.key] then
				done[job.key] = { part = part, mid = mid, mesh = mesh, faces = faces, stay = job.stay, refs = 0, map = job.map }
			else -- карту сменили, пока делали
				Forge.faces -= faces
				part:Destroy()
				mesh:Destroy()
			end
		end)
		if not ok then
			if why == "full" then -- места нет: пока возьмут форму попроще
				asked[job.key] = nil
				full[job.key] = os.clock()
				continue
			end
			if asked[job.key] then done[job.key] = false end
			if Forge.made == 0 then
				Forge.off = true
				warn(`MeshForge: no meshes: {why}`)
			else
				warn(`MeshForge: {job.key}: {why}`)
			end
		end
	end
	busy = false
end

-- Копия формы и середина её сетки. nil: ещё не готова (тогда спросить позже) или сеток нет совсем (Forge.off).
-- make(rest) строит данные, dress настраивает образец. stay: нужна на всех картах (звери), Forge.sweep её не тронет.
-- rich: самая подробная. glow: Roblox темнит цвета точек, степень меньше единицы возвращает яркость.
function Forge.take(key: string, make: (() -> ()) -> any, dress: ((MeshPart) -> ())?, stay: boolean?, rich: boolean?, glow: number?): (MeshPart?, Vector3?)
	local have = done[key]
	if have then
		have.refs += 1 -- сколько копий живо: форму без копий можно освободить
		local copy = have.part:Clone()
		copy.Destroying:Once(function()
			have.refs -= 1
		end)
		return copy, have.mid
	end
	if have == nil and not asked[key] and not Forge.off and not (full[key] and os.clock() - full[key] < 10) then
		full[key] = nil
		asked[key] = true
		table.insert(queue, { key = key, make = make, dress = dress, stay = stay == true, rich = rich == true, glow = glow or 1, map = Level.id })
		if not busy then
			task.spawn(work)
		end
	end
	return nil, nil
end
-- Карта сменилась: формы, которых больше нигде нет, освобождаем. Заказы прошлой карты снимаем, новые не трогаем.
function Forge.sweep()
	table.clear(full)
	for i = #queue, 1, -1 do
		if not queue[i].stay and queue[i].map ~= Level.id then
			asked[queue[i].key] = nil
			table.remove(queue, i)
		end
	end
	for key, d in table.clone(done) do
		if d == false then
			done[key], asked[key] = nil, nil
		elseif d.refs <= 0 and not d.stay and d.map ~= Level.id then
			toss(key)
		end
	end
end
function Forge.left(): number
	return #queue + (if busy then 1 else 0)
end
function Forge.failed(key: string): boolean
	return Forge.off or done[key] == false or full[key] ~= nil
end

return Forge
