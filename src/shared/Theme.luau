-- Внешний вид игры: цвета и материалы. Файл графики (klarik9107).
-- Стиль «Ночной док»: тёмный металл станции, яркими остаются только роботы и точка доставки.
-- Небо и свет: src/client/Atmosphere.client.luau
return {
	Floor = { Color = Color3.fromRGB(50, 68, 116), Material = Enum.Material.DiamondPlate },
	Wall = { Color = Color3.fromRGB(125, 148, 190), Material = Enum.Material.Metal },
	Crate = { Color = Color3.fromRGB(196, 140, 72), Material = Enum.Material.WoodPlanks }, -- ящик, который можно сломать
	Cell = { Color = Color3.fromRGB(205, 90, 255), Material = Enum.Material.Neon }, -- батарейка с секундами
	Goal = { Color = Color3.fromRGB(0, 190, 60), Material = Enum.Material.Neon },
	Eye = { Color = Color3.fromRGB(190, 245, 255), Material = Enum.Material.Neon },
	Robot = { Color = Color3.fromRGB(225, 75, 0), Material = Enum.Material.Neon }, -- светится, чтобы был заметнее эха
	Echo = { Color = Color3.fromRGB(60, 160, 255), Material = Enum.Material.Neon }, -- светится, как голограмма
	HitColor = Color3.fromRGB(225, 0, 40), -- цвет робота при ударе об эхо
	EchoTransparency = 0.35,
}
