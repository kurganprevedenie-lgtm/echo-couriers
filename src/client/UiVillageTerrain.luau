-- Виджет подсказки о дорожном покрытии, подключается только для уровня «Деревня».
local Widget = {}
function Widget.new(gui)
	local label = Instance.new("TextLabel")
	label.Name = "VillageSurface"
	label.AnchorPoint = Vector2.new(0.5,0)
	label.Position = UDim2.new(0.5,0,0,124)
	label.Size = UDim2.fromOffset(250,30)
	label.BackgroundColor3 = Color3.fromRGB(58,41,26)
	label.BackgroundTransparency = 0.12
	label.TextColor3 = Color3.fromRGB(255,220,132)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.Visible = false
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0,8)
	corner.Parent = label
	return label
end
function Widget.update(label, state, surface)
	if state ~= "drive" then label.Visible = false; return end
	label.Visible = surface == "mud" or surface == "pothole"
	if surface == "mud" then
		label.Text = "ГРЯЗЬ · скорость ограничена"
	elseif surface == "pothole" then
		label.Text = "ЯМА · сильное замедление"
	end
end
return Widget
