-- Небо и свет стиля «Ночной док». Файл графики (klarik9107).
-- Только внешний вид: на езду, запись и столкновения не влияет.
local Lighting = game:GetService("Lighting")

Lighting.ClockTime = 0 -- полночь: тёмное небо со звёздами
Lighting.Brightness = 2
-- Ночью солнца нет, поэтому станцию освещает ровный холодный свет.
Lighting.Ambient = Color3.fromRGB(165, 175, 205)
Lighting.OutdoorAmbient = Color3.fromRGB(165, 175, 205)
