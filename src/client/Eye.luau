-- Видна ли точка на экране прямо сейчас (klarik9107). Расчёт в src/shared/Sight.luau, камеру берём раз в кадр.
-- Берём с запасом: камера за кадр успевает повернуться, а у предмета есть тень.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Sight = require(Shared:WaitForChild("Sight"))

local SPARE = 3
local sight: Sight.Sight? = nil
local at: CFrame? = nil

RunService.RenderStepped:Connect(function()
	sight = nil
end)

local turnOf = 0
RunService.RenderStepped:Connect(function()
	turnOf += 1
end)

local Eye = {}

-- Пора ли двигать предмет номер n. На экране: каждый кадр, а если он далеко и крошечный, то раз в два или три кадра.
-- За экраном: раз в двенадцать кадров, чтобы предмет не остался на старом месте, когда камера туда приедет.
function Eye.wants(n: number, x: number, y: number, z: number, r: number): boolean
	return Eye.due(turnOf + n, x, y, z, r)
end

-- Для тех, кто на слабом телефоне сам пропускает кадры. k: номер предмета плюс счёт только тех кадров, что он не пропустил.
-- С общим счётом чётность может не совпасть никогда, и предмет замрёт.
-- least: чаще чем раз в столько кадров не двигать.
function Eye.due(k: number, x: number, y: number, z: number, r: number, least: number?): boolean
	return k % math.max(Eye.rate(x, y, z, r), least or 1) == 0
end

-- Медленному (жители, звери, вертушки) в стороне от машины хватает каждого второго кадра: шаг меньше десятой доли stud.
Eye.ASIDE = 18
function Eye.slow(x: number, z: number, carX: number, carZ: number): number
	return if (x - carX) ^ 2 + (z - carZ) ^ 2 > Eye.ASIDE * Eye.ASIDE then 2 else 1
end

-- Раз в сколько кадров двигать.
function Eye.rate(x: number, y: number, z: number, r: number): number
	return if Eye.sees(x, y, z, r) then Sight.every(sight :: Sight.Sight, x, y, z, r) else 12
end

function Eye.sees(x: number, y: number, z: number, r: number): boolean
	local camera = workspace.CurrentCamera
	local s = sight
	if not s or at ~= camera.CFrame then
		at = camera.CFrame
		local c = camera.CFrame
		local l, rr, u, size = c.LookVector, c.RightVector, c.UpVector, camera.ViewportSize
		s = Sight.new({ c.X, c.Y, c.Z }, { l.X, l.Y, l.Z }, { rr.X, rr.Y, rr.Z }, { u.X, u.Y, u.Z }, camera.FieldOfView, size.X / math.max(size.Y, 1))
		sight = s
	end
	return Sight.sees(s :: Sight.Sight, x, y, z, r + SPARE)
end

return Eye
