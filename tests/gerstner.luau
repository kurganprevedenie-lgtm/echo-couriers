-- Волны Герстнера и отражение Френеля. luau tests/gerstner.luau
local G = require("../src/shared/Gerstner")
for name, set in { sea = G.SEA, river = G.RIVER } do
	local top, low, high, side = G.top(set), 9, -9, 0
	for n = 1, 4000 do
		local x, z, t = n * 7.13 % 200 - 100, n * 3.77 % 200 - 100, n * 0.37
		local dx, dy, dz, nx, ny, nz = G.at(set, x, z, t)
		assert(math.abs(dy) <= top + 1e-6, name .. ": выше предела")
		assert(math.abs(nx * nx + ny * ny + nz * nz - 1) < 1e-6 and ny > 0.2, name .. ": волна завернулась")
		low, high, side = math.min(low, dy), math.max(high, dy), math.max(side, math.abs(dx), math.abs(dz))
		-- нормаль сходится с настоящим наклоном поверхности
		local e = 1e-3
		local ax, ay, az = G.at(set, x + e, z, t)
		local bx, by, bz = G.at(set, x, z + e, t)
		local ux, uy, uz, vx, vy, vz = e + ax - dx, ay - dy, az - dz, bx - dx, by - dy, e + bz - dz
		local cx, cy, cz = uz * vy - uy * vz, ux * vz - uz * vx, uy * vx - ux * vy
		local m = -math.sqrt(cx * cx + cy * cy + cz * cz)
		if cy > 0 then m = -m end
		assert(math.abs(cx / m - nx) + math.abs(cy / m - ny) + math.abs(cz / m - nz) < 0.35, `{name}: нормаль {cx / m} {cy / m} {cz / m} вместо {nx} {ny} {nz}`)
	end
	assert(high > top * 0.6 and low < -top * 0.6 and side < 6, name .. ": волны нет")
end
assert(math.abs(G.fresnel(1) - G.F0) < 1e-6 and G.fresnel(0) == 1 and G.fresnel(0.3) > G.fresnel(0.6), "Френель")
assert(G.glint(0, 1, 0, 0, 1, 0, 0, 1, 0) == 1 and G.glint(0, 1, 0, 0, 1, 0, 1, 0, 0) == 0, "блик")
local r, g, b = G.shade({ 0.1, 0.3, 0.5 }, { 0.8, 0.9, 1 }, { 1, 1, 1 }, 1, 0, 0, 1)
assert(math.abs(r - 0.8) < 1e-6 and math.abs(b - 1) < 1e-6 and g <= 1, "вскользь видно небо")
print("OK: волны Герстнера")
