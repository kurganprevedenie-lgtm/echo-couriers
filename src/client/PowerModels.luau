-- Детали прокачки машины (klarik9107): неон, трубы, бампер, спойлер, плавники, турбины, крылья, корона.
-- Машина смотрит в -Z, пол на y = 0, тележка 3.6 на 6. c: пять цветов карты (Streak.colors), wing: вид крыльев (CarPower.wing).
-- Группы: glow светится, wingL и wingR машут, spin крутится. Вместе не больше 48 деталей.
local M = Enum.Material
local rgb, turn, move, pi = Color3.fromRGB, CFrame.Angles, CFrame.new, math.pi
local CHROME, INK, WHITE, GOLD = rgb(214, 224, 238), rgb(38, 42, 60), rgb(252, 252, 255), rgb(255, 204, 84)
local V = Vector3.new

local Models: { [string]: (k: any, c: { Color3 }, wing: string) -> () } = {}

function Models.neon(k, c)
	k.g("glow")
	k.both(function(s) k.box(s * 2.25, 0.35, 0.2, 0.34, 0.24, 5.6, c[1], nil, M.Neon) end)
	k.box(0, 0.35, -3.2, 3.6, 0.24, 0.34, c[1], nil, M.Neon)
	k.box(0, 0.35, 3.6, 3.6, 0.24, 0.34, c[1], nil, M.Neon)
end

function Models.pipes(k, c)
	k.both(function(s)
		k.tube(s * 1.15, 1.05, 3.9, 1.7, 0.85, 0.85, CHROME, turn(0, pi / 2, 0), M.Metal)
		k.tube(s * 1.15, 1.05, 4.72, 0.16, 1.02, 1.02, c[2], turn(0, pi / 2, 0))
	end)
end

function Models.plow(k, c) -- бампер с клыками и дугой огней
	k.tube(0, 0.95, -3.5, 4.5, 0.8, 0.8, CHROME, nil, M.Metal)
	k.both(function(s)
		k.wedge(s * 1.5, 0.95, -4.1, 0.6, 0.6, 1, c[3])
		k.g("glow") k.egg(s * 0.7, 1.55, -3.5, 0.7, 0.7, 0.5, WHITE, nil, M.Neon) k.g("body")
	end)
end

function Models.spoiler(k, c)
	k.both(function(s)
		k.box(s * 1.4, 2.6, 3.7, 0.3, 2, 0.7, INK, turn(0.25, 0, 0))
		k.box(s * 2.75, 3.8, 4.05, 0.24, 1.2, 1.7, c[2])
	end)
	k.box(0, 3.65, 4.05, 5.5, 0.3, 1.5, c[1], turn(0.16, 0, 0))
	k.g("glow") k.box(0, 3.72, 4.85, 5.3, 0.22, 0.2, c[5], nil, M.Neon)
end

function Models.fins(k, c)
	k.both(function(s)
		for i = 0, 1 do
			k.box(s * (2.35 + i * 0.2), 1.35 + i * 0.35, 1.2 + i * 1.1, 0.24, 1, 1.9, c[i + 2], turn(0.35, 0, -s * 0.5))
		end
		k.g("glow") k.box(s * 2.3, 1.05, -0.9, 0.24, 0.24, 2.4, c[5], nil, M.Neon) k.g("body")
	end)
end

function Models.turbo(k, c) -- две турбины по бокам от труб
	k.both(function(s)
		k.tube(s * 2.35, 1.75, 3.2, 1.9, 1.35, 1.35, c[4], turn(0, pi / 2, 0))
		k.tube(s * 2.35, 1.75, 2.25, 0.2, 1.55, 1.55, CHROME, turn(0, pi / 2, 0), M.Metal)
		k.g(if s < 0 then "spinL" else "spinR") k.box(s * 2.35, 1.75, 2.12, 1.3, 0.26, 0.1, INK) k.g("glow")
		k.egg(s * 2.35, 1.75, 4.2, 1.05, 1.05, 0.7, c[1], nil, M.Neon) k.g("body")
	end)
	k.pivots.spinL, k.pivots.spinR = V(-2.35, 1.75, 2.12), V(2.35, 1.75, 2.12)
end

-- Четыре пера с каждой стороны, от корня назад веером.
function Models.wings(k, c, kind)
	k.both(function(s)
		k.g(if s < 0 then "wingL" else "wingR")
		for i = 0, 3 do
			local long = 5.6 - i * 0.9
			local at = move(s * 1.9, 2, 0.1 + i * 0.35) * turn(0, -s * (0.1 + i * 0.27), 0) * move(s * long / 2, i * 0.05, 0)
			local p, r = at.Position, at.Rotation
			local color = c[i % 4 + 1]
			if kind == "crystal" then
				k.box(p.X, p.Y, p.Z, long, 0.5, 0.5, color:Lerp(WHITE, 0.15), r * turn(pi / 4, 0, 0), if i == 1 then M.Neon else nil)
			elseif kind == "panel" then
				k.box(p.X, p.Y, p.Z, long, 0.16, 1, if i % 2 == 0 then color else WHITE, r)
			elseif kind == "flame" then
				k.egg(p.X, p.Y, p.Z, long * 1.05, 0.3, 0.95 - i * 0.1, color, r, M.Neon)
			elseif kind == "petal" then
				k.egg(p.X, p.Y, p.Z, long * 0.95, 0.24, 1.9 - i * 0.2, color, r)
			elseif kind == "fin" then
				k.egg(p.X, p.Y, p.Z, long * 1.05, 0.2, 1.4, color, r, if i == 0 then M.Neon else nil)
			else
				k.egg(p.X, p.Y, p.Z, long * 1.1, 0.26, 1.1, if i == 3 then WHITE else color, r)
			end
		end
	end)
	k.pivots.wingL, k.pivots.wingR = V(-1.9, 2, 0.6), V(1.9, 2, 0.6)
end

function Models.crown(k) -- золотое колесо лучей на земле вокруг машины: видно с любой высоты
	k.g("spin")
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		k.box(math.cos(a) * 6.1, 0.4, math.sin(a) * 6.1, if i % 2 == 0 then 1.7 else 0.9, 0.14, if i % 2 == 0 then 0.5 else 0.3, GOLD, turn(0, -a, 0), M.Neon)
	end
	k.pivots.spin = V(0, 0.4, 0)
end

return Models
