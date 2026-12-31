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

-- Пора ли двигать предмет номер n. На экране: каждый кадр. За экраном: раз в двенадцать кадров,
-- чтобы предмет не остался на старом месте, когда камера туда приедет.
function Eye.wants(n: number, x: number, y: number, z: number, r: number): boolean
	return (turnOf + n) % 12 == 0 or Eye.sees(x, y, z, r)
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
