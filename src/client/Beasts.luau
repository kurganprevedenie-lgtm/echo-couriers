-- Переодевает фигурки зверей (klarik9107): вместо шариков PetModel сетки из src/shared/Fauna.luau. Движения и места остаются прежними.
-- Пока сетка не готова или сеток нет (MeshForge.off), зверь выглядит по-старому.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared:WaitForChild("EnvironmentConfig"))
local Fauna = require(Shared:WaitForChild("Fauna"))
local Forge = require(script.Parent:WaitForChild("MeshForge"))
local V = Vector3.new

local Beasts = {}
local shapes: { [string]: any } = {} -- посчитанный зверь живёт, пока из него не сделают все части

local function shape(key: string, name: string, kind: number): any
	local s = shapes[key]
	if not s then
		s = Fauna.make(name, kind)
		shapes[key] = s
	end
	return s
end

-- body: из PetModel.make. kind: расцветка. done вызывается, когда зверь переоделся.
function Beasts.dress(body: any, name: string, kind: number, done: (() -> ())?)
	if not Config.Nature or not Config.Enabled or Forge.off then
		return
	end
	task.spawn(function()
		kind = (kind - 1) % Fauna.kinds[name] + 1
		local key = `{name}{kind}`
		local info = shape(key, name, kind)
		local names = {}
		for part in info.meshes do
			table.insert(names, part)
		end
		table.sort(names)
		local got = {}
		for _ = 1, 400 do -- ждём очередь MeshForge до сорока секунд
			local all = true
			for _, part in names do
				if got[part] then continue end
				local new, mid = Forge.take(`{key}_{part}`, function()
					return shape(key, name, kind).meshes[part]
				end, function(p: MeshPart)
					p.Name, p.DoubleSided, p.CastShadow = part, true, part == "body"
					p.Material = if info.material then (Enum.Material :: any)[info.material] else Enum.Material.SmoothPlastic
				end, false, false, 0.7)
				if new and mid then
					got[part] = { part = new, mid = mid }
				elseif Forge.failed(`{key}_{part}`) then
					all = false
					for _, g in got do g.part:Destroy() end
					return
				else
					all = false
				end
			end
			if all then break end
			task.wait(0.1)
			if body.gone then
				for _, g in got do g.part:Destroy() end
				return
			end
		end
		for _, part in names do
			if not got[part] then
				for _, g in got do g.part:Destroy() end
				return
			end
		end
		shapes[key] = nil
		local pieces = {}
		local size = body.scale * body.shown
		for _, part in names do
			local g = got[part]
			local full = g.part.Size
			g.part.Size = full * size
			g.part.Parent = body.model
			table.insert(pieces, { part = g.part, rest = CFrame.new(g.mid), size = full, group = part })
		end
		for _, old in body.pieces do
			old.part:Destroy()
		end
		local pivots = {}
		for group, p in info.pivots do
			pivots[group] = V(p[1], p[2], p[3])
		end
		body.pieces, body.pivots, body.real = pieces, pivots, true
		if done then done() end
	end)
end

return Beasts
