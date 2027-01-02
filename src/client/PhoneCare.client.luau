-- Слабый телефон (klarik9107): дальние огни, частицы и прозрачные детали отдыхают, ближние остаются. Стало быстро: всё возвращаем.
-- Сколько оставить: Budget.WEAK. Мелкие детали и тени карты прячет MapTrim.luau, это соседнее дело.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Budget = require(Shared:WaitForChild("Budget"))
local Pace = require(Shared:WaitForChild("Pace"))

local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
local pace, check, gather = Pace.new(), 0, 0
type Thing = { object: any, at: BasePart, off: boolean }
local lights: { Thing }, fumes: { Thing }, glass: { Thing } = {}, {}, {}
local busy = false

local function rest(t: Thing, off: boolean, clear: boolean)
	if t.off == off then
		return
	end
	t.off = off
	if clear then
		t.object.LocalTransparencyModifier = if off then 1 else 0
	else
		t.object.Enabled = not off
	end
end

local function wake()
	for n, list in { lights, fumes, glass } do
		for _, t in list do
			rest(t, false, n == 3)
		end
		table.clear(list)
	end
end

local function collect()
	busy = true
	-- Кто отдыхал, продолжает отдыхать: иначе при каждом пересчёте всё вокруг мигнёт.
	local known: { [any]: Thing } = {}
	for _, list in { lights, fumes, glass } do
		for _, t in list do
			known[t.object] = t
		end
	end
	local fresh: { { Thing } } = { {}, {}, {} }
	local count = 0
	for _, d in workspace:GetDescendants() do
		count += 1
		if count % 700 == 0 then
			task.wait() -- карта большая: ищем по частям
		end
		if d:IsA("Light") or d:IsA("ParticleEmitter") then
			local at = d:FindFirstAncestorWhichIsA("BasePart")
			if at and ((d :: any).Enabled ~= false or known[d] and known[d].off) then -- выключенные не трогаем: ими управляет их хозяин
				table.insert(fresh[if d:IsA("Light") then 1 else 2], known[d] or { object = d, at = at, off = false })
			end
		elseif d:IsA("BasePart") and d.Transparency > 0.05 and d.Transparency < 1 and d.Material ~= Enum.Material.Neon and not d:IsDescendantOf(world) then -- машины, эхо и точка доставки видны всегда
			table.insert(fresh[3], known[d] or { object = d, at = d, off = false })
		elseif known[d] then
			rest(known[d], false, true) -- стала непрозрачной: больше не наша
		end
	end
	-- Чего на карте сейчас нет (тень улетела, салют погас), то возвращаем: иначе вернётся невидимым.
	for _, list in fresh do
		for _, t in list do
			known[t.object] = nil
		end
	end
	for object, t in known do
		rest(t, false, object:IsA("BasePart"))
	end
	if pace.weak then
		lights, fumes, glass = fresh[1], fresh[2], fresh[3]
	else -- пока искали, телефон ожил
		wake()
	end
	busy = false
end

RunService.RenderStepped:Connect(function(dt)
	local was = pace.weak
	local weak = Pace.feed(pace, dt)
	if was and not weak then
		wake()
		gather = 0
	end
	if not weak or busy then
		return
	end
	check -= dt
	gather -= dt
	if check > 0 then
		return
	end
	check = 0.5
	-- В меню, на арене босса и в сцене света и так мало, а он там нужен.
	if world:GetAttribute("Menu") == true or world:FindFirstChild("BossArena") then
		wake()
		gather = 0
		return
	end
	if gather <= 0 then
		gather = 8
		task.spawn(collect)
		return
	end
	local eye = workspace.CurrentCamera.CFrame
	local focus = eye.Position
	if eye.LookVector.Y < -0.1 then
		focus += eye.LookVector * (focus.Y / -eye.LookVector.Y)
	end
	for n, list in { lights, fumes, glass } do
		local gaps = {}
		for i, t in list do
			gaps[i] = (t.at.Position - focus).Magnitude
		end
		local kept = Budget.keep(gaps, if n == 1 then Budget.WEAK.light elseif n == 2 then Budget.WEAK.emit else Budget.WEAK.glass)
		for i, t in list do
			rest(t, not kept[i], n == 3)
		end
	end
end)
