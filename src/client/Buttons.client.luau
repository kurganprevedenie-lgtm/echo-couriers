-- Все кнопки мягко нажимаются: чуть сжались под пальцем и пружинят обратно. Работает само для любой новой кнопки.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local DOWN = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local UP = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function watch(object: Instance)
	if not object:IsA("TextButton") or object:FindFirstChildWhichIsA("UIScale") then
		return
	end
	local scale = Instance.new("UIScale")
	scale.Name = "Press"
	scale.Parent = object
	local function go(info: TweenInfo, size: number)
		TweenService:Create(scale, info, { Scale = size }):Play()
	end
	object.MouseButton1Down:Connect(function()
		if object.Active then
			go(DOWN, 0.94)
		end
	end)
	-- Палец могли увести в сторону, поэтому отпускаем и по уходу с кнопки.
	object.MouseButton1Up:Connect(function()
		go(UP, 1)
	end)
	object.MouseLeave:Connect(function()
		go(UP, 1)
	end)
end

local place = Players.LocalPlayer:WaitForChild("PlayerGui")
place.DescendantAdded:Connect(watch)
for _, object in place:GetDescendants() do
	watch(object)
end
