-- Чем заняты жители, когда стоят (klarik9107): метут, поливают, читают, жонглируют, фотографируют, отдыхают. Без Roblox API, тест tests/chores.luau.
-- Рисует src/client/Strollers.client.luau, вещи и значки в ChoreProps.luau.
local Chores = {}
Chores.ACTS = { "sweep", "water", "read", "juggle", "photo", "sit" }
-- Поливать под водой, в шахте и на чердаке нечего.
local INSTEAD = { abyss = { water = "photo" }, mine = { water = "sweep" }, attic = { water = "read" }, iceport = { water = "juggle" }, dock = { water = "sweep" } }

-- Углы рук, головы и тела (радианы) и на сколько опуститься: 1 сидит.
export type Pose = { armL: number, armR: number, sideL: number, sideR: number, nod: number, look: number, lean: number, sway: number, low: number, tool: number }

function Chores.of(map: string, order: number, home: number): string
	local act = Chores.ACTS[(order * 5 + home * 7) % #Chores.ACTS + 1]
	return (INSTEAD[map] and INSTEAD[map][act]) or act
end

function Chores.pose(act: string, t: number): Pose
	local p = { armL = 0, armR = 0, sideL = 0, sideR = 0, nod = 0, look = 0, lean = 0, sway = 0, low = 0, tool = 0 }
	if act == "sweep" then
		local s = math.sin(t * 3.4)
		p.armL, p.armR, p.sway, p.nod, p.tool = 0.9 + s * 0.15, 1.1 - s * 0.15, s * 0.22, -0.25, s * 0.45
	elseif act == "water" then
		p.armR, p.nod, p.look, p.tool = 1.2 + math.sin(t * 1.2) * 0.08, -0.2, math.sin(t * 0.6) * 0.3, math.sin(t * 1.2) * 0.12
	elseif act == "read" then
		p.armL, p.armR, p.nod, p.look = 1.25, 1.25, -0.32, math.sin(t * 1.6) * 0.16
		p.tool = math.max(math.sin(t * 0.7) - 0.93, 0) * 10 -- перелистнул страницу
	elseif act == "juggle" then
		p.armL, p.armR, p.nod, p.look = 1.2 + math.sin(t * 7) * 0.35, 1.2 - math.sin(t * 7) * 0.35, 0.18, math.sin(t * 3.5) * 0.12
	elseif act == "photo" then
		p.armL, p.armR, p.nod, p.sway = 1.55, 1.55, -0.05, math.sin(t * 0.8) * 0.2
	elseif act == "sit" then
		p.low, p.armL, p.armR, p.nod, p.look = 1, 0.5, 0.5, math.sin(t * 1.1) * 0.06, math.sin(t * 0.5) * 0.35
	end
	return p
end

-- Мячик номер i у жонглёра: вбок и вверх от рук.
function Chores.ball(i: number, count: number, t: number): (number, number)
	local k = (t * 0.9 + i / count) % 1
	return 0.9 - 1.8 * k, 4 * k * (1 - k) * 2.6
end

-- Зевает вечером: раз в 9 секунд на полторы. seed: у каждого в своё время.
function Chores.yawn(t: number, seed: number, dark: number): number
	if dark < 0.6 then
		return 0
	end
	local at = (t + seed * 2.7) % 9
	return if at < 1.5 then math.sin(at / 1.5 * math.pi) else 0
end

return Chores
