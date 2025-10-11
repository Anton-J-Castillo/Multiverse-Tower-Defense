local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerGenerator = {}

function TowerGenerator.GenerateColor(Rarity)
	if Rarity == "Common" then
		return Color3.fromRGB(184, 184, 184)
	elseif Rarity == "Rare" then
		return Color3.fromRGB(0, 0, 255)
	elseif Rarity == "Epic" then
		return Color3.fromRGB(170, 0, 255)
	elseif Rarity == "Legendary" then
		return Color3.fromRGB(255, 255, 0)
	elseif Rarity == "Mythic" then
		return Color3.fromRGB(255, 85, 255)
	elseif Rarity == "Godly" then
		return Color3.fromRGB(255, 170, 0)
	elseif Rarity == "Celestial" then
		return Color3.fromRGB(255, 85, 127)
	elseif Rarity == "Divine" then
		return Color3.fromRGB(85, 255, 255)
	elseif Rarity == "Ultimate" then
		return Color3.fromRGB(0, 170, 0)
	elseif Rarity == "Immortal" then
		return Color3.fromRGB(255, 255, 255)
	elseif Rarity == "Secret" then
		return Color3.fromRGB(0, 0, 0)
	end
end

return TowerGenerator
