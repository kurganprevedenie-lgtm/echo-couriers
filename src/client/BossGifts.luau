-- Подарки боссам в финале (klarik9107): то самое, за что босс говорит спасибо в BossList. И его танец радости.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(Shared:WaitForChild("BossKit"))

local C, A = CFrame.new, CFrame.Angles
local rgb, pi, sin, cos = Color3.fromRGB, math.pi, math.sin, math.cos
local WHITE, DARK, GOLD, RED = rgb(255, 250, 240), rgb(44, 40, 60), rgb(255, 206, 78), rgb(236, 70, 76)

local BossGifts = {}

-- Модели около шести studs, середина в нуле.
local MODELS: { [string]: (any) -> () } = {
	dock = function(k) -- набор гаек на доске
		k.box(0, 0, 0.5, 7, 5, 0.5, rgb(60, 84, 150))
		for i = 0, 5 do
			local x, y = (i % 3 - 1) * 2.1, if i < 3 then 1.2 else -1.2
			local size = 1 + i % 3 * 0.35
			for j = 0, 2 do
				k.box(x, y, 0, size * 1.5, size * 0.86, 0.7, if i % 2 == 0 then GOLD else rgb(206, 216, 232), k.M.Metal, 0, 0, j * 60)
			end
			k.disc(x, y, -0.05, size * 0.8, 0.75, DARK)
		end
	end,
	moscow = function(k) -- связка баранок
		for i = 0, 6 do
			local a = i / 7 * 2 * pi
			k.hoop(sin(a) * 2.5, cos(a) * 2.5, i % 2 * 0.5, 0.85, 0.75, rgb(226, 160, 86), nil, 9, true)
			k.ball(sin(a) * 2.5, cos(a) * 2.5 + 0.9, i % 2 * 0.5 - 0.4, 0.25, WHITE)
		end
		k.egg(0, 3.8, 0, 1.6, 0.8, 0.6, RED)
	end,
	garden = function(k) -- мешок удобрений с клубникой
		k.egg(0, -0.4, 0, 4.6, 5.4, 3.2, rgb(214, 180, 124))
		k.tube(0, 2.1, 0, 1.5, 0.8, rgb(112, 190, 84))
		k.egg(0, 2.9, 0, 3, 1.2, 2.2, rgb(214, 180, 124))
		k.egg(0, -0.5, -1.55, 2, 2.4, 0.6, RED)
		k.egg(0, 0.7, -1.6, 1.5, 0.5, 0.6, rgb(84, 176, 76))
		for i = 0, 4 do
			k.ball((i % 3 - 1) * 0.5, -0.2 - math.floor(i / 3) * 0.7, -1.85, 0.2, GOLD)
		end
	end,
	abyss = function(k) -- связка тёплых носков
		local colors = { RED, rgb(80, 180, 240), GOLD, rgb(120, 210, 110) }
		for i = 0, 3 do
			local x, c = (i - 1.5) * 1.8, colors[i + 1]
			k.tube(x, 0.8, 0, 1.3, 3.2, c)
			k.egg(x, -1.1, -0.6, 1.4, 1.4, 2.6, c)
			k.tube(x, 2.4, 0, 1.6, 0.7, WHITE)
			k.tube(x, 0.8, 0, 1.36, 0.5, WHITE)
		end
		k.box(0, 3, 0, 7.6, 0.3, 0.3, rgb(170, 120, 70))
	end,
	village = function(k) -- шляпа с пером
		k.disc(0, -1.2, 0, 7.4, 0.5, rgb(222, 176, 92), nil, 90)
		k.tube(0, 0.4, 0, 4.2, 3, rgb(236, 194, 112))
		k.egg(0, 1.9, 0, 4.2, 1.4, 4.2, rgb(236, 194, 112))
		k.tube(0, -0.5, 0, 4.4, 0.9, RED)
		k.egg(2.3, 1.4, 0, 0.5, 4.4, 1.2, rgb(90, 190, 230), nil, 0, 0, -24)
		k.ball(2, -0.5, -0.8, 0.9, GOLD)
	end,
	kitchen = function(k) -- солонка
		k.tube(0, -0.6, 0, 3.4, 4.4, rgb(150, 214, 246))
		k.tube(0, -1.6, 0, 3.1, 2.6, WHITE)
		k.tube(0, 2, 0, 3.6, 1.1, rgb(190, 200, 218), k.M.Metal)
		k.egg(0, 2.6, 0, 3.4, 1.5, 3.4, rgb(210, 220, 236), k.M.Metal)
		for i = 0, 4 do
			k.ball(sin(i * 1.257) * 0.8, 3.25, cos(i * 1.257) * 0.8, 0.35, DARK)
		end
		k.box(0, -0.6, -1.7, 1.8, 1.8, 0.2, RED)
	end,
	attic = function(k) -- маслёнка
		k.tube(0, -1.2, 0, 4, 2.6, rgb(214, 90, 64), k.M.Metal)
		k.egg(0, 0.2, 0, 3.8, 1.8, 3.8, rgb(236, 120, 84), k.M.Metal)
		k.stick(0, 0.8, 0, 3.2, 3.2, 0, 0.5, GOLD, k.M.Metal)
		k.hoop(-2.4, -0.8, 0, 1.2, 0.4, GOLD, k.M.Metal, 10, true)
		k.egg(3.6, 2.4, 0, 0.7, 1, 0.7, rgb(255, 220, 90), k.M.Neon)
	end,
	mine = function(k) -- щётка
		k.box(0, 0.8, 0, 6.4, 1.1, 2, rgb(150, 96, 200))
		k.egg(3.6, 0.8, 0, 2.4, 1.1, 1.4, rgb(150, 96, 200))
		for i = 0, 6 do
			for j = -1, 1 do
				k.box(-2.7 + i * 0.85, -0.5, j * 0.6, 0.35, 1.7, 0.35, if (i + j) % 2 == 0 then rgb(120, 240, 255) else WHITE)
			end
		end
		k.gem(0, 1.3, 0, 0.8, 1.2, rgb(255, 118, 214))
	end,
	aul = function(k) -- бурка с меховым воротом
		k.egg(0, -0.6, 0, 5.6, 6, 2.4, rgb(66, 56, 62))
		k.box(0, 1.8, 0, 6.8, 1.2, 1.8, rgb(66, 56, 62))
		for i = 0, 6 do
			k.ball((i - 3) * 0.7, 2.7 - math.abs(i - 3) * 0.16, -0.5, 1.1, rgb(236, 226, 206))
		end
		k.box(0, -0.8, -1.25, 0.4, 4.4, 0.2, GOLD)
		k.both(function(s)
			k.box(s * 1, 0.9, -1.2, 1.3, 0.3, 0.2, GOLD)
		end)
	end,
	iceport = function(k) -- расчёска
		k.box(0, 1.4, 0, 7, 1.4, 0.7, rgb(80, 200, 214))
		for i = 0, 10 do
			k.box((i - 5) * 0.62, -0.6, 0, 0.3, 2.8, 0.5, rgb(130, 226, 236))
		end
		k.both(function(s)
			k.egg(s * 3.4, 0.6, 0, 0.9, 3.4, 0.8, rgb(80, 200, 214))
		end)
		k.gem(0, 1.1, -0.45, 0.7, 0.8, GOLD)
	end,
	volcano = function(k) -- мороженое
		for i = 0, 4 do
			k.tube(0, -3 + i * 0.7, 0, 0.7 + i * 0.55, 0.75, if i % 2 == 0 then rgb(226, 160, 86) else rgb(206, 136, 66))
		end
		k.ball(-0.9, 1, 0, 2.6, rgb(255, 150, 190))
		k.ball(0.9, 1, 0, 2.6, rgb(150, 226, 190))
		k.ball(0, 2.6, 0, 2.6, WHITE)
		k.ball(0, 4, 0, 0.9, RED)
		k.stick(1, 2.6, 0, 2, 4.8, 0, 0.35, rgb(170, 100, 60))
	end,
	airport = function(k) -- свисток
		k.disc(-0.8, -0.4, 0, 4.2, 2, rgb(255, 176, 48), k.M.Metal)
		k.box(1.8, 0.9, 0, 4.2, 1.6, 2, rgb(255, 176, 48), k.M.Metal)
		k.disc(-0.8, -0.4, 0, 1.6, 2.1, DARK)
		k.box(0.9, 1.75, 0, 0.8, 0.2, 1.4, DARK)
		k.hoop(-2.6, 1.8, 0, 0.8, 0.3, WHITE, k.M.Metal, 8, true)
	end,
	lunapark = function(k) -- кролик с бантом
		k.egg(0, -1, 0, 3.2, 3.6, 2.8, WHITE)
		k.ball(0, 1.6, -0.2, 2.7, WHITE)
		k.both(function(s)
			k.egg(s * 0.75, 3.9, 0, 0.9, 3.2, 0.6, WHITE, nil, 0, 0, -s * 10)
			k.egg(s * 0.75, 3.9, -0.26, 0.45, 2.4, 0.3, rgb(255, 160, 190), nil, 0, 0, -s * 10)
			k.ball(s * 0.55, 1.8, -1.45, 0.45, DARK)
			k.egg(s * 0.7, 0.1, -1.3, 1.2, 0.8, 0.5, RED, nil, 0, 0, s * 20)
			k.egg(s * 0.9, -2.6, -0.7, 1.1, 0.7, 1.8, WHITE)
		end)
		k.ball(0, 1.35, -1.6, 0.4, rgb(255, 120, 160))
	end,
}
function BossGifts.get(id: string): any
	return Kit.build("BossPresent", function(k)
		k.group("body", nil, 0, 0, 0)
		MODELS[id](k)
	end)
end

-- Танец радости. t: секунды, k: 0..1 насколько разошёлся.
local DANCE: { [string]: (number, number) -> CFrame } = {
	dock = function(t, k) -- грузно переступает
		return C(sin(t * 5) * 1.6 * k, math.abs(cos(t * 5)) * 0.8 * k, 0) * A(0, 0, sin(t * 5) * 0.1 * k)
	end,
	moscow = function(t, k) -- кружится, как волчок
		return C(0, math.abs(sin(t * 7)) * 1 * k, 0) * A(0, t * 3.4 * k, 0)
	end,
	garden = function(t, k) -- качается, как на ветру
		return A(sin(t * 3.4) * 0.1 * k, sin(t * 2) * 0.4 * k, cos(t * 3.4) * 0.16 * k)
	end,
	abyss = function(t, k) -- плавает вверх и вниз
		return C(0, (1 + sin(t * 3)) * 2.2 * k, 0) * A(0, sin(t * 1.5) * 0.9 * k, 0)
	end,
	village = function(t, k) -- прыгает с поворотом
		return C(0, math.abs(sin(t * 5)) * 3 * k, 0) * A(0, math.floor(t * 5 / pi) % 2 * 0.7 * k - 0.35 * k, 0)
	end,
	kitchen = function(t, k) -- пружинит, как крышка на пару
		return C(0, math.abs(sin(t * 9)) * 1.3 * k, 0) * A(0, sin(t * 4.5) * 0.5 * k, sin(t * 18) * 0.03 * k)
	end,
	attic = function(t, k) -- тик-так
		local side = sin(t * 4)
		return A(0, 0, math.sign(side) * math.min(math.abs(side) * 2, 1) * 0.15 * k)
	end,
	mine = function(t, k) -- высоко подпрыгивает и хлопает крыльями
		return C(0, math.abs(sin(t * 4)) * 4.4 * k, 0) * A(-0.12 * k, sin(t * 2) * 0.3 * k, 0)
	end,
	aul = function(t, k) -- лезгинка: боком туда и обратно
		return C(sin(t * 2.6) * 4 * k, math.abs(sin(t * 10)) * 0.9 * k, 0) * A(0, cos(t * 2.6) * 0.7 * k, 0)
	end,
	iceport = function(t, k) -- переваливается с боку на бок
		return C(0, math.abs(sin(t * 4)) * 0.7 * k, 0) * A(0, 0, sin(t * 4) * 0.2 * k)
	end,
	volcano = function(t, k) -- топает так, что земля дрожит
		return C(0, math.max(sin(t * 6), 0) * 1.8 * k, 0) * A(sin(t * 6) * 0.08 * k, sin(t * 1.5) * 0.35 * k, 0)
	end,
	airport = function(t, k) -- взлетает и делает круг
		return C(sin(t * 2.6) * 4 * k, (3 + sin(t * 5)) * k, cos(t * 2.6) * 3 * k) * A(0, sin(t * 2.6) * 0.5 * k, -cos(t * 2.6) * 0.25 * k)
	end,
	lunapark = function(t, k) -- пируэт и поклон
		local u = t % 2.4
		local spin = math.min(u / 1.3, 1)
		return C(0, sin(spin * pi) * 2 * k, 0) * A(-math.max(sin((u - 1.4) * pi), 0) * 0.35 * k, spin * 2 * pi * k, 0)
	end,
}
function BossGifts.dance(id: string, t: number, k: number): CFrame
	return DANCE[id](t, k)
end

-- Как босс переносит удар. f: 1 сразу после попадания и плавно до нуля.
local HIT: { [string]: (number, number) -> CFrame } = {
	dock = function(f, t) return A(f * 0.2, 0, sin(t * 40) * f * 0.12) end, -- звенит железом
	moscow = function(f) return C(0, sin(f * pi) * 2.4, 0) * A(f * 0.12, 0, 0) end, -- подскакивает
	garden = function(f, t) return A(f * 0.38, 0, sin(t * 14) * f * 0.12) end, -- откидывается
	abyss = function(f) return C(0, -f * 3, 0) * A(f * 0.16, 0, 0) end, -- приседает на щупальца
	village = function(f) return A(0, f * 2 * pi, 0) end, -- крутится на палке
	kitchen = function(f, t) return C(0, sin(t * 34) * f * 0.5, 0) * A(-f * 0.2, 0, 0) end, -- булькает
	attic = function(f) return A(0, 0, sin(f * pi * 3) * 0.24) end, -- качается, как маятник
	mine = function(f) return C(0, 0, f * 2) * A(f * 0.34, 0, 0) end, -- встаёт на дыбы
	aul = function(f, t) return C(sin(t * 50) * f * 0.6, 0, f * 2.4) end, -- пятится, сыплются камни
	iceport = function(f) return A(f * 0.1, 0, f * 0.34) end, -- валится на бок
	volcano = function(f, t) return C(0, -f * 1.2 + math.abs(sin(t * 30)) * f, 0) * A(f * 0.18, 0, 0) end, -- прячется в панцирь
	airport = function(f, t) return C(0, sin(f * pi) * 4, f * 1.5) * A(f * 0.2, 0, sin(t * 26) * f * 0.14) end, -- взлетает
	lunapark = function(f) return C(0, sin(f * pi) * 1.4, 0) * A(0, -f * 2 * pi, f * 0.1) end, -- пируэт
}
function BossGifts.hit(id: string, flinch: number, t: number): CFrame
	return if flinch < 0.01 then C() else HIT[id](flinch, t)
end

return BossGifts
