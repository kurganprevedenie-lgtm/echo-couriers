-- Фоторежим парада: позы машины, рамки и камера вокруг неё. Без Roblox API, тест tests/photo.luau.
export type Pose = { up: number, pitch: number, roll: number, spin: number } -- высота, нос вверх, наклон вбок, поворот
export type View = { car: number, pose: number, frame: number, turn: number, lift: number, far: number }
type Rgb = { number }
export type Frame = { border: Rgb, side: number, top: number, text: Rgb, dots: { Rgb }, round: boolean } -- side, top: толщина, доля меньшей стороны экрана

local Photo = {
	MIN_LIFT = 0.3, -- ниже камера упиралась бы в стены
	MAX_LIFT = 1.35,
	MIN_FAR = 10,
	MAX_FAR = 60,
	FOCUS = 3, -- смотрим на персонажа, а не на колёса
}

Photo.poses = {
	{ up = 0, pitch = 0, roll = 0, spin = 0 },
	{ up = 1, pitch = 0.55, roll = 0, spin = 0 }, -- на задних колёсах
	{ up = 0.7, pitch = 0, roll = 0.5, spin = 0.3 }, -- на двух боковых
	{ up = 3, pitch = 0.3, roll = -0.15, spin = 0 }, -- прыжок
	{ up = 1.15, pitch = -0.7, roll = 0, spin = -0.4 }, -- стойка на носу
} :: { Pose }

Photo.frames = {
	{ border = { 255, 241, 202 }, side = 0.035, top = 0.1, text = { 23, 30, 50 }, dots = {}, round = false }, -- открытка
	{ border = { 23, 30, 50 }, side = 0.05, top = 0.1, text = { 79, 238, 187 }, dots = { { 255, 206, 78 }, { 255, 241, 202 }, { 120, 170, 255 } }, round = true }, -- космос
	{ border = { 255, 105, 125 }, side = 0.05, top = 0.1, text = { 255, 241, 202 }, dots = { { 255, 206, 78 }, { 79, 238, 187 }, { 255, 241, 202 } }, round = false }, -- праздник
	{ border = { 0, 0, 0 }, side = 0, top = 0, text = { 0, 0, 0 }, dots = {}, round = false }, -- без рамки
} :: { Frame }

-- Камера спереди и чуть сбоку: видно лицо. yaw: куда смотрит машина.
function Photo.front(yaw: number): number
	return yaw + math.pi + 0.6
end

function Photo.new(car: number, yaw: number): View
	return { car = car, pose = 1, frame = 1, turn = Photo.front(yaw), lift = 0.55, far = 16 }
end

function Photo.next(index: number, count: number): number
	return index % math.max(count, 1) + 1
end

-- Палец прошёл dx, dy точек по экрану высотой height.
function Photo.drag(view: View, dx: number, dy: number, height: number)
	local k = 3 / math.max(height, 1)
	view.turn = (view.turn - dx * k) % (math.pi * 2)
	view.lift = math.clamp(view.lift + dy * k, Photo.MIN_LIFT, Photo.MAX_LIFT)
end

-- Больше единицы: ближе (пальцы раздвинули или крутнули колесо).
function Photo.zoom(view: View, ratio: number)
	view.far = math.clamp(view.far / math.clamp(ratio, 0.5, 2), Photo.MIN_FAR, Photo.MAX_FAR)
end

-- Где камера относительно точки, на которую смотрит.
function Photo.eye(view: View): (number, number, number)
	local flat = math.cos(view.lift) * view.far
	return math.sin(view.turn) * flat, math.sin(view.lift) * view.far, math.cos(view.turn) * flat
end

return Photo
