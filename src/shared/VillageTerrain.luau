-- Для общего Driving: использовать только если переданный активный уровень имеет terrainAt.
-- Старые уровни сохраняют прежнюю скорость. Ямы и грязь не считаются ударами.
local Terrain = {}
function Terrain.speedFactor(level, x: number, z: number): number
	if level.terrainAt then
		local _, factor = level.terrainAt(x,z)
		return factor
	end
	return 1
end
return Terrain
