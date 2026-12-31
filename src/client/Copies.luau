-- Одинаковые предметы (klarik9107): первый собираем из деталей, остальные копируем с него целиком. Карта строится быстрее.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PetModel = require(Shared:WaitForChild("PetModel"))

local Copies = {}
local samples: { [any]: PetModel.Body } = setmetatable({}, { __mode = "k" }) :: any

-- build: функция сборки, она же ключ. Одна функция обязана всегда собирать одно и то же.
function Copies.new(name: string, build: (any) -> any, scale: number): PetModel.Body
	local sample = samples[build]
	if not sample or sample.scale ~= scale then
		sample = PetModel.make(name, build, scale)
		samples[build] = sample
	end
	local model = sample.model:Clone()
	local parts = model:GetChildren()
	if #parts ~= #sample.pieces then
		return PetModel.make(name, build, scale) -- сборка положила в модель лишнее: копия не сойдётся по номерам
	end
	local pieces = table.create(#parts)
	for i, piece in sample.pieces do
		local copy = table.clone(piece)
		copy.part = parts[i] :: BasePart
		pieces[i] = copy
	end
	return { model = model, pieces = pieces, scale = scale, pivots = sample.pivots, floats = sample.floats, shown = 1 }
end

return Copies
