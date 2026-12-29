-- Оживляет лицо персонажа: находит на модели глаза и рот, моргает, смотрит по сторонам и говорит. Когда, решает src/shared/Face.luau.
-- Глаза это детали с именем Eye_Neon или атрибутом Eye. Не нашёл глаз или рта: просто не трогает.
local Face = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Face"))

local FaceRig = {}

local INK = Color3.fromRGB(38, 30, 44)
local V = Vector3.new

type Piece = { part: BasePart, at: Vector3, size: Vector3, aside: Vector3, color: Color3, material: Enum.Material, see: number, dark: boolean }
type Eye = { pieces: { Piece }, big: Piece, lid: BasePart, skin: Color3? }
export type Rig = { eyes: { Eye }, meshes: { Piece }, mouth: { Piece }, shut: boolean }

-- Вызывать до Dances.rig: веки должны двигаться вместе с головой.
function FaceRig.new(model: Model): Rig
	local base = model.WorldPivot
	local all: { Piece } = {}
	local cores: { Piece } = {}
	local rig: Rig = { eyes = {}, meshes = {}, mouth = {}, shut = false }
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local rest = base:ToObjectSpace(p.CFrame)
			-- Размер в осях модели: детали бывают повёрнуты.
			local r, u, l = rest.RightVector, rest.UpVector, rest.LookVector
			local s = p.Size
			local size = V(
				math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z,
				math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z,
				math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z
			)
			local c = p.Color
			local piece = { part = p, at = rest.Position, size = size, aside = V(r.X, u.X, -l.X), color = c, material = p.Material, see = p.Transparency, dark = c.R + c.G + c.B < 0.75 }
			if p.Name == "Eye_Neon" or p:GetAttribute("Eye") then
				if p:IsA("MeshPart") then
					table.insert(rig.meshes, piece) -- оба глаза одной деталью
				else
					table.insert(cores, piece)
				end
			end
			table.insert(all, piece)
		end
	end
	if #cores == 0 then
		return rig
	end
	-- Середина лица: у модели с посылкой сбоку она не совпадает с серединой модели.
	local left, right, top = math.huge, -math.huge, -math.huge
	for _, c in cores do
		left, right, top = math.min(left, c.at.X), math.max(right, c.at.X), math.max(top, c.at.Y)
	end
	local middle, wide = (left + right) / 2, (right - left) / 2
	-- Середина лица ниже глаз: это рот экранных лиц.
	local used: { [Piece]: boolean } = {}
	for _, side in { -1, 1 } do
		local low, high = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
		local pieces: { Piece } = {}
		for _, c in cores do
			if (c.at.X - middle) * side > wide * 0.42 then
				low, high = low:Min(c.at - c.size / 2), high:Max(c.at + c.size / 2)
				table.insert(pieces, c)
				used[c] = true
			end
		end
		if #pieces == 0 then
			continue
		end
		local center, span = (low + high) / 2, high - low
		-- Белок, зрачок и блики рядом с найденным глазом.
		for _, p in all do
			local d = p.at - center
			if not used[p] and math.abs(d.X) < span.X * 0.55 and math.abs(d.Y) < span.Y * 0.55 and math.abs(d.Z) < 0.7 and p.size.X < span.X * 2.1 and p.size.Y < span.Y * 2.1 then
				table.insert(pieces, p)
				used[p] = true
			end
		end
		if #pieces > 12 then -- у паучихи глаз много: пусть смотрит всеми
			continue
		end
		local big, dark = pieces[1], false
		for _, p in pieces do
			if p.size.X * p.size.Y > big.size.X * big.size.Y then
				big = p
			end
			dark = dark or p.dark
		end
		if not dark then -- светящиеся глаза на экране: соседние детали это очки и рамка, их не трогаем
			for i = #pieces, 1, -1 do
				if not table.find(cores, pieces[i]) then
					used[pieces[i]] = nil
					table.remove(pieces, i)
				end
			end
			big = pieces[1]
		end
		-- Цвет века: как у головы за глазом.
		local skin, room = nil, math.huge
		for _, p in all do
			local d, half = p.at - big.at, p.size / 2
			if not used[p] and math.abs(d.X) < half.X and math.abs(d.Y) < half.Y and p.size.X > big.size.X * 1.3 and math.abs(d.Z) < half.Z and p.size.X < room and not p.dark then
				skin, room = p.color, p.size.X
			end
		end
		local lid = Instance.new("Part")
		lid.Name = "Eye_Neon"
		lid.Size = V(big.size.X * 0.82, math.max(big.size.Y * 0.11, 0.06), 0.06)
		lid.Color = if dark and not big.dark then INK else pieces[1].color
		lid.Material = if dark then Enum.Material.SmoothPlastic else pieces[1].material
		lid.Transparency = 1
		lid.Anchored, lid.CanCollide, lid.CanQuery, lid.CanTouch, lid.CastShadow = true, false, false, false, false
		lid.CFrame = base * CFrame.new(big.at.X, big.at.Y - big.size.Y * 0.08, big.at.Z - big.size.Z / 2 - 0.03)
		lid.Parent = model
		table.insert(rig.eyes, { pieces = pieces, big = big, lid = lid, skin = if not dark then nil elseif skin then skin elseif #pieces > 1 then big.color else nil }) -- глаз на ножке: белок остаётся на месте
	end
	-- Рот: светящиеся чёрточки посередине или тёмная полоска под глазами.
	for _, c in cores do
		if not used[c] and math.abs(c.at.X - middle) < wide * 0.45 and c.at.Y < top - 0.2 then
			table.insert(rig.mouth, c)
		end
	end
	if #rig.mouth == 0 then
		-- Сначала тёмная полоска, не нашлась: светящаяся или коричневая улыбка.
		for _, soft in { false, true } do
			local best: Piece? = nil
			for _, p in all do
				local down, c = top - p.at.Y, p.color
				local fits = p.dark or (soft and (p.material == Enum.Material.Neon or c.R + c.G + c.B < 1.35))
				local close = if soft then wide * 0.3 else wide * 0.12
				if fits and not used[p] and math.abs(p.at.X - middle) < close and down > wide * 0.3 and down < wide * 2.2 and (soft or p.size.X >= p.size.Y) and p.size.X < wide * (if soft then 0.7 else 1.4) and p.size.Y < wide * (if soft then 0.35 else 0.5) and (not best or p.at.Z - p.size.Z / 2 < best.at.Z - best.size.Z / 2) then
					best = p
				end
			end
			if best then
				rig.mouth[1] = best
				for _, p in all do -- улыбка бывает из нескольких кусочков
					if soft and p ~= best and not used[p] and p.color == best.color and math.abs(p.at.X - middle) < wide and math.abs(p.at.Y - best.at.Y) < wide * 0.3 and math.abs(p.at.Z - best.at.Z) < wide * 0.6 and p.size.X < wide * 0.7 and p.size.Y < wide * 0.35 then
						table.insert(rig.mouth, p)
					end
				end
				break
			end
		end
	end
	return rig
end

-- Вытянуть деталь по высоте в осях модели, какой бы стороной она ни была повёрнута.
local function tall(piece: Piece, k: number)
	local frame, s = piece.part.CFrame, piece.part:GetAttribute("FaceSize") :: Vector3?
	if not s then
		s = piece.part.Size
		piece.part:SetAttribute("FaceSize", s)
	end
	local size = s :: Vector3
	local x, y, z = math.abs(frame.RightVector.Y), math.abs(frame.UpVector.Y), math.abs(frame.LookVector.Y)
	piece.part.Size = if y >= x and y >= z then V(size.X, size.Y * k, size.Z) elseif x >= z then V(size.X * k, size.Y, size.Z) else V(size.X, size.Y, size.Z * k)
end

-- После того, как танец расставил детали. open: насколько открыт рот.
-- ahead: не водить глазами. Нужно там, где модель двигают целиком через PivotTo: сдвиг зрачков копился бы с каждым кадром.
function FaceRig.update(rig: Rig, t: number, seed: number, open: number, ahead: boolean?)
	local shut = Face.blink(t, seed)
	if shut ~= rig.shut then
		rig.shut = shut
		for _, m in rig.meshes do
			tall(m, if shut then 0.12 else 1)
		end
		for _, eye in rig.eyes do
			eye.lid.Transparency = if shut then 0 else 1
			for _, p in eye.pieces do
				if p == eye.big and eye.skin then
					p.part.Color = if shut then eye.skin else p.color
					p.part.Material = if shut then Enum.Material.SmoothPlastic else p.material
				else
					p.part.Transparency = if shut then 1 else p.see
				end
			end
		end
	end
	local look = if ahead then 0 else Face.look(t, seed)
	if look ~= 0 then
		for _, eye in rig.eyes do
			for _, p in eye.pieces do
				if p ~= eye.big then -- зрачки и блики едут вбок, белок стоит
					p.part.CFrame *= CFrame.new(p.aside * look * eye.big.size.X * 0.1)
				end
			end
		end
	end
	for _, p in rig.mouth do
		tall(p, 1 + open * 1.2)
	end
end

return FaceRig
