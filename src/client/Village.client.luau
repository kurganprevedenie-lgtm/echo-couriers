-- Деревня: отдельный декор и свет, только когда выбрана пятая карта.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Level = require(Shared:WaitForChild("Level"))
local Village = require(Shared:WaitForChild("LevelVillage"))
local Scenery = require(script.Parent:WaitForChild("VillageScenery"))
local MapLight = require(script.Parent:WaitForChild("MapLight"))
local MapEase = require(Shared:WaitForChild("MapEase"))
local world = workspace:WaitForChild("EchoCouriersWorld", math.huge)
MapLight.add("village", {
    ClockTime = 16.2,
    Brightness = 2.3,
    Ambient = Color3.fromRGB(159, 153, 128),
    OutdoorAmbient = Color3.fromRGB(172, 182, 150),
})
local revision = 0
local function refresh()
    revision += 1
    local mine = revision
    local old = world:FindFirstChild("VillageScenery")
    if old then old:Destroy() end
    if Level.id ~= "village" then return end
    -- Attribut Level ставится до постройки пола/стен. defer — после синхронной сборки.
    task.defer(function()
        if revision == mine and world:GetAttribute("Level") == "village" then
            Scenery.build(world, Village)
            -- Тени только там, где их видно: мелочь и плоские детали без тени, телефону легче.
            for _, folder in world:GetChildren() do
                if folder.Name:find("^Village") then
                    for _, p in folder:GetDescendants() do
                        if p:IsA("BasePart") and p.CastShadow then
                            p.CastShadow = MapEase.cast(p.Size, p.CFrame, p.Material == Enum.Material.Neon, p.Transparency)
                        end
                    end
                end
            end
        end
    end)
end
world:GetAttributeChangedSignal("Level"):Connect(refresh)
refresh()
