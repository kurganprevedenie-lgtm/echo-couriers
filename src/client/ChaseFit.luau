-- Расставляет экран «Облавы» под размер окна (klarik9107). Числа считает ChaseLayout, здесь только запись в объекты.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Layout = require(Shared:WaitForChild("ChaseLayout"))
local setText = require(script.Parent:WaitForChild("SetText"))

-- Надписи, которые на телефоне другие: там нет клавиш.
local KEYS = {
	Veil = { "Пауза\nP или нажми сюда: дальше", "Пауза\nНажми, чтобы ехать дальше" },
	Hint = { "Пробел: включить", "Нажми: включить" },
	Again = { "Ещё раз (R)", "Ещё раз" },
}

-- extra: объекты, у которых в игре своё имя или его нет.
return function(gui: Instance, extra: { [string]: GuiObject })
	local scales: { [Instance]: UIScale } = setmetatable({}, { __mode = "k" }) :: any
	local seen = ""
	local card: Instance? = nil
	return function(viewport: Vector2, touch: boolean, state: string)
		local result = gui:FindFirstChild("Result")
		local now = `{viewport.X} {viewport.Y} {touch} {state}`
		if now == seen and result == card then
			return -- ничего не поменялось
		end
		seen, card = now, result
		local boxes = Layout.boxes(viewport.X, viewport.Y, touch, state)
		for _, name in { "Score", "Event", "Status", "Alarm", "Slots", "Active", "Message", "Count", "Levels", "Crew", "Pocket", "Dash", "Map", "Leave", "Pause", "Result" } do
			local object = (extra[name] or gui:FindFirstChild(name)) :: any
			local box = boxes[name]
			if object and not box then
				object.Position = UDim2.fromOffset(-4000, 0) -- сейчас не нужен
			elseif object and box then
				local limit = object:FindFirstChildOfClass("UISizeConstraint")
				if limit then
					limit:Destroy() -- ширину уже посчитал ChaseLayout
				end
				local scale = scales[object]
				if not scale then
					scale = Instance.new("UIScale")
					scale.Parent = object
					scales[object] = scale
				end
				scale.Scale = box.scale
				object.AnchorPoint = Vector2.zero
				object.Position, object.Size = UDim2.fromOffset(box.x, box.y), UDim2.fromOffset(box.w, box.h)
				if box.text and object:IsA("TextLabel") then
					object.TextSize = box.text
				end
			end
		end
		for name, words in KEYS do
			local label = gui:FindFirstChild(name, true)
			if label then
				setText(label :: any, words[if touch then 2 else 1])
			end
		end
	end
end
