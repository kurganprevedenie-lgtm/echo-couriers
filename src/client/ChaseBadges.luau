-- Форма бригад дронов «Облавы» (klarik9107): в порту фуражка, на рынке колпак, на заводе каска, в парке шляпа лесника.
-- Дрон собран у начала координат, шапку ставим на самую высокую деталь. Дальше она ездит вместе с моделью.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))
local rgb, move = Color3.fromRGB, CFrame.new
local WHITE, INK, GOLD = rgb(248, 250, 255), rgb(26, 32, 52), rgb(255, 206, 78)

local HATS = {
	function(k) -- порт
		k.up(0, 0.2, 0, 0.4, 1.7, INK) k.up(0, 0.55, 0, 0.4, 2, WHITE) k.box(0, 0.12, -0.95, 1.3, 0.14, 0.7, INK) k.egg(0, 0.38, -0.92, 0.4, 0.4, 0.2, GOLD)
	end,
	function(k) -- рынок
		k.up(0, 0.3, 0, 0.6, 1.5, WHITE)
		k.both(function(s) k.egg(s * 0.5, 0.95, 0, 1.1, 0.9, 1.1, WHITE) end)
		k.egg(0, 1.1, 0.2, 1.1, 1, 1.1, WHITE) k.up(0, 0.12, 0, 0.2, 1.56, rgb(226, 84, 74))
	end,
	function(k) -- завод
		k.egg(0, 0.25, 0, 2, 1.5, 2.1, rgb(255, 196, 50)) k.up(0, 0.1, -0.15, 0.16, 2.4, rgb(255, 196, 50)) k.box(0, 0.75, 0, 0.35, 0.6, 1.7, WHITE)
		k.egg(0, 0.5, -1, 0.5, 0.5, 0.3, rgb(255, 250, 210), nil, Enum.Material.Neon)
	end,
	function(k) -- парк
		k.up(0, 0.08, 0, 0.16, 2.6, rgb(92, 120, 70)) k.up(0, 0.5, 0, 0.8, 1.4, rgb(112, 146, 82)) k.up(0, 0.25, 0, 0.22, 1.46, rgb(150, 104, 66))
		k.egg(0.75, 0.75, 0, 0.3, 0.9, 0.6, rgb(255, 150, 80), CFrame.Angles(0, 0, -0.4))
	end,
}

return function(model: Model, size: number, district: number)
	local top = 0
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and math.abs(p.Position.X) < 0.8 * size then
			top = math.max(top, p.Position.Y + math.min(p.Size.X, p.Size.Y) / 2)
		end
	end
	local hat = PetModel.make("Badge", HATS[district], 0.95 * size)
	PetModel.place(hat, move(0, top - 0.15 * size, 0), {})
	for _, p in hat.model:GetChildren() do
		(p :: BasePart).CastShadow = false
		p.Parent = model
	end
	hat.model:Destroy()
end
