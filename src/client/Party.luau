-- Праздник «Общей посылки»: из-под карты взлетают шарики и медленно падает конфетти. Тихо, дорогу не закрывает, ничего не твёрдое.
local RunService = game:GetService("RunService")
local Party = {}

local rgb = Color3.fromRGB
local COLORS = { rgb(240, 92, 110), rgb(255, 212, 92), rgb(110, 224, 196), rgb(96, 150, 240), rgb(255, 146, 196) }
local TIME, COUNT = 12, 16
local link: RBXScriptConnection? = nil
local folder: Folder? = nil

function Party.stop()
	if link then
		link:Disconnect()
		link = nil
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
end

local function part(shape: Enum.PartType, size: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Shape, p.Size, p.Color, p.Material = shape, size, color, Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = folder
	return p
end

-- focus: где сейчас машина. Шарики по кругу вокруг неё, в середине пусто: дорогу видно.
function Party.start(focus: Vector3)
	Party.stop()
	folder = Instance.new("Folder");
	(folder :: Folder).Name = "Party"
	local balloons = {}
	for i = 1, COUNT do
		local a, r = i / COUNT * math.pi * 2, 17 + i % 4 * 5
		local color = COLORS[i % #COLORS + 1]
		balloons[i] = {
			ball = part(Enum.PartType.Ball, Vector3.one * (2.2 + i % 3 * 0.4), color), string = part(Enum.PartType.Block, Vector3.new(0.08, 2.6, 0.08), rgb(250, 248, 255)),
			at = Vector3.new(focus.X + math.cos(a) * r, -3, focus.Z + math.sin(a) * r), late = i % 5 * 0.7, pace = 2.6 + i % 3 * 0.5,
		}
	end
	local bits = {}
	for i = 1, 30 do
		local a, r = i * 2.4, 6 + i % 7 * 4
		bits[i] = { part = part(Enum.PartType.Block, Vector3.new(0.7, 0.06, 0.45), COLORS[i % #COLORS + 1]), at = Vector3.new(focus.X + math.cos(a) * r, 18 + i % 6 * 2.4, focus.Z + math.sin(a) * r) }
	end
	;(folder :: Folder).Parent = workspace
	local t = 0
	link = RunService.RenderStepped:Connect(function(dt)
		t += dt
		if t > TIME then
			Party.stop()
			return
		end
		for i, b in balloons do
			local y = math.max(t - b.late, 0) * b.pace
			local spot = CFrame.new(b.at + Vector3.new(math.sin(t * 1.1 + i) * 0.8, y, math.cos(t * 0.9 + i) * 0.6))
			b.ball.CFrame, b.string.CFrame = spot, spot * CFrame.new(0, -2.4, 0)
		end
		for i, b in bits do
			local y = b.at.Y - t * (1.6 + i % 3 * 0.3)
			b.part.CFrame = CFrame.new(b.at.X + math.sin(t * 1.7 + i) * 1.4, math.max(y, -4), b.at.Z) * CFrame.Angles(t * 2 + i, t * 1.3, i)
		end
	end)
end

return Party
