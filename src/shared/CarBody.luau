-- Кузов машины как живой (klarik9107): пружинит на кочках, посылка ездит в кузове, копится грязь и снег, дымит труба.
-- Только картинка, на езду не влияет. Без Roblox API, тест tests/carbody.luau. Рисует SkinFollow.client.luau.
local CarMotion = require("./CarMotion")

export type Body = {
	y: number, fall: number, -- на сколько кузов сейчас выше обычного и как быстро движется
	parcel: number, -- куда съехала посылка вбок
	dirt: number, snow: number, smoke: number, -- 0..1
	phase: number, ground: string, shine: number, was: number, -- shine: сколько ещё блестеть после мытья
}
local CarBody = { UP = 0.4, DOWN = -0.28, SLIDE = 0.5 }

-- Какая дорога трясёт и пачкает: сила кочек, грязь за секунду.
local GROUNDS: { [string]: { number } } = { gravel = { 1, 0.012 }, grass = { 1.5, 0.018 }, mud = { 1.2, 0.35 }, pothole = { 2.6, 0.05 } }

function CarBody.new(): Body
	return { y = 0, fall = 0, parcel = 0, dirt = 0, snow = 0, smoke = 0, phase = 0, ground = "", shine = 0, was = 0 }
end

function CarBody.step(b: Body, m: CarMotion.Motion, dt: number, ground: string, fall: string?, crashed: boolean)
	dt = math.min(dt, 0.05)
	local speed = math.min(math.abs(m.speed), 45)
	local g = GROUNDS[ground]
	b.phase += speed * dt
	-- Ямка или удар: толчок один раз. На гравии и траве мелкая дрожь.
	if ground ~= b.ground then
		if ground == "pothole" and speed > 6 then
			b.fall = -4.5
		end
		b.ground = ground
	end
	if crashed then
		b.fall = 5
	end
	local shake = if g then math.sin(b.phase * 1.9) * math.sin(b.phase * 0.73) * g[1] * speed / 32 * 45 else 0
	b.fall += (-150 * b.y - 11 * b.fall + shake * 2) * dt
	b.y = math.clamp(b.y + b.fall * dt, CarBody.DOWN, CarBody.UP)
	-- Посылка съезжает наружу поворота и возвращается.
	local want = math.clamp(m.roll * -2.6, -CarBody.SLIDE, CarBody.SLIDE)
	b.parcel += (want - b.parcel) * (1 - math.exp(-6 * dt))
	-- Грязь копится на ходу, дождь её смывает. Отмылась дочиста: машина блестит.
	if fall == "rain" then
		b.dirt = math.max(b.dirt - dt / 9, 0)
	elseif g then
		b.dirt = math.min(b.dirt + g[2] * dt * speed / 32, 1)
	end
	b.was = if b.dirt > 0.3 then 1 elseif b.dirt == 0 then 0 else b.was
	if b.dirt < 0.02 and b.was == 1 then
		b.was, b.shine = 0, 1.5
	end
	b.shine = math.max(b.shine - dt, 0)
	-- Снег ложится, пока едешь спокойно. На рывке и от удара слетает.
	if crashed or CarMotion.dashing(m) then
		b.snow = math.max(b.snow - dt * 4, if crashed then 0 else b.snow * 0.2)
		b.snow = if crashed then 0 else b.snow
	else
		b.snow = math.clamp(b.snow + (if fall == "snow" then dt / 16 else -dt / 8), 0, 1)
	end
	-- Дым: гуще на разгоне, на стоянке чуть-чуть.
	local load = if m.pitch > 0.03 then 1 elseif speed > 4 then 0.35 else 0.15
	b.smoke += (load - b.smoke) * (1 - math.exp(-5 * dt))
end

return CarBody
