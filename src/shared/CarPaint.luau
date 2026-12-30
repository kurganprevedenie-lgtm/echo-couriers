-- Ставит раскраску и наклейку из Paints.luau на обычную тележку (klarik9107).
local Paints = require(script.Parent:WaitForChild("Paints"))
local PetModel = require(script.Parent:WaitForChild("PetModel"))
local SkinModel = require(script.Parent:WaitForChild("SkinModel"))

local CarPaint = {}
-- Крылья обычной тележки красим по их цвету из SkinModel.luau: отдельного имени у них нет.
local function fender(c: Color3): boolean
	return math.round(c.R * 255) == 200 and math.round(c.G * 255) == 78 and math.round(c.B * 255) == 20
end

-- Вызывать сразу после SkinModel.new("cart"). Новые детали едут вместе с кузовом. false: раскраски с таким именем нет.
function CarPaint.dress(car: SkinModel.Car, paint: string?, sticker: string?, scale: number?): boolean
	if car.id ~= "cart" then
		return false
	end
	local rows = Paints.rows(paint, sticker)
	if #rows > 0 then
		local extra = PetModel.make("Paint", function(k)
			for _, r in rows do
				k.g(r.group)
				local at, size, turn = r.at, r.size, r.turn
				local make = if r.shape == "box" then k.box elseif r.shape == "egg" then k.egg elseif r.shape == "tube" then k.tube else k.wedge
				make(at[1], at[2], at[3], size[1], size[2], size[3], Color3.fromRGB(r.color[1], r.color[2], r.color[3]), CFrame.Angles(turn[1], turn[2], turn[3]), if r.neon then Enum.Material.Neon else nil)
			end
		end, scale)
		for _, piece in extra.pieces do
			piece.part.CastShadow = false
			piece.part.Parent = car.body.model
			table.insert(car.body.pieces, piece)
		end
		extra.model:Destroy()
	end
	local p = paint and Paints.byId[paint]
	if p then
		SkinModel.paint(car, Color3.fromRGB(p.body[1], p.body[2], p.body[3]))
		for _, piece in car.body.pieces do
			if fender(piece.part.Color) then
				piece.part.Color = Color3.fromRGB(p.wing[1], p.wing[2], p.wing[3])
			end
		end
	end
	return p ~= nil
end

-- Тележка эха: такая же, как у игрока, но приклеена к роботу и ничего не считает на ходу. Возвращает высоту сиденья.
function CarPaint.echo(root: BasePart, color: Color3, paint: string?, sticker: string?): number
	local car = SkinModel.new("cart")
	SkinModel.paint(car, color)
	CarPaint.dress(car, paint, sticker)
	SkinModel.pose(car, CFrame.identity, 0, 0)
	for _, piece in car.body.pieces do
		local p = piece.part
		if string.sub(piece.group, 1, 4) == "hurt" then
			p:Destroy() -- вмятин на эхе не видно, телефону легче
			continue
		end
		p.Anchored, p.CanCollide, p.Massless, p.CastShadow = false, false, true, false
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1 = root, p
		weld.C0 = CFrame.new(0, -1.5, 0) * p.CFrame
		weld.Parent = p
	end
	car.body.model.Name = "EchoCart"
	car.body.model.Parent = root
	return car.seat
end

return CarPaint
