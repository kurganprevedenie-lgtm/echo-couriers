-- Походка (klarik9107): углы рук и ног по фазе шага. Без Roblox API, тест tests/strolls.luau.
-- Ноги у моделей отдельно не названы, поэтому Gait.side узнаёт их по месту: внизу и сбоку.
local Gait = {}

export type Pose = { legL: number, legR: number, liftL: number, liftR: number, armL: number, armR: number, bob: number, roll: number, twist: number, nod: number }

-- x: середина детали, half: полуширина, top: верх детали. tall: рост. Возвращает "legL", "legR" или nil.
function Gait.side(x: number, half: number, top: number, tall: number): string?
	if top > tall * 0.31 or math.abs(x) < tall * 0.03 or math.abs(x) < half * 0.55 then
		return nil
	end
	return if x < 0 then "legL" else "legR"
end

-- phase: растёт с пройденным путём. power: 0 стоит, 1 идёт. legs: есть ли у модели ноги, без них переваливается.
function Gait.pose(phase: number, power: number, legs: boolean): Pose
	local s, c = math.sin(phase), math.cos(phase)
	return {
		legL = s * 0.62 * power, legR = -s * 0.62 * power,
		liftL = math.max(c, 0) * 0.055 * power, liftR = math.max(-c, 0) * 0.055 * power, -- доля роста: нога, которая идёт вперёд, поднята
		armL = -s * 0.55 * power, armR = s * 0.55 * power,
		bob = (if legs then math.abs(c) * 0.035 else math.abs(s) * 0.09) * power,
		roll = s * (if legs then 0.045 else 0.13) * power,
		twist = s * 0.09 * power,
		nod = math.sin(phase * 2) * 0.035 * power,
	}
end

return Gait
