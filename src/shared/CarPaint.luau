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

-- Цвет эха: передать в SkinModel.ghost.
function CarPaint.echo(paint: string?): Color3
	local c = Paints.echo(paint)
	return Color3.fromRGB(c[1], c[2], c[3])
end

return CarPaint
