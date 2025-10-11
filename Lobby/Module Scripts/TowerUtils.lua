local TowerInfo = require(game.ReplicatedStorage.Configs:WaitForChild("TowerInfo"))

local TowerUtils = {}

function TowerUtils.CreateTower(name: string, rarity: string): TowerInfo.TowerInstance
	return {
		UUID = game.HttpService:GenerateGUID(false),
		Name = name,
		Rarity = rarity,
		
		Trait = "None",
		Artifact = "None",
		Level = 1,
		Experience = 0,
		IsAscended = false,
		IsShiny = false,
		Duplicates = 0,
		Damage = 0,
	}
end

function TowerUtils.GetExp(rarity:string)
	if rarity then
		if rarity == "Common" then
			local Exp = 100
			return Exp
		elseif rarity == "Rare" then
			local Exp = 250
			return Exp
		elseif rarity == "Epic" then
			local Exp = 500
			return Exp
		elseif rarity == "Legendary" then
			local Exp = 1500
			return Exp
		elseif rarity == "Mythic" then
			local Exp = 3000
			return Exp
		elseif rarity == "Godly" then
			local Exp = 6500
			return Exp
		elseif rarity == "Celestial" then
			local Exp = 8000
			return Exp
		elseif rarity == "Divine" then
			local Exp = 10500
			return Exp
		elseif rarity == "Ultimate" then
			local Exp = 14000
			return Exp
		elseif rarity == "Immortal" then
			local Exp = 17500
			return Exp
		elseif rarity == "Secret" then
			local Exp = 5000
			return Exp
		end
	end 
end

function TowerUtils.GetRequiredExp(towerInstance)
	if towerInstance.Level > 0 and towerInstance.Level <= 15 then
		local RequiredExp = 200 
		return RequiredExp
	elseif towerInstance.Level > 15 and towerInstance.Level <= 30 then
		local RequiredExp = 600 
		return RequiredExp
	elseif towerInstance.Level > 30 and towerInstance.Level <= 45 then
		local RequiredExp = 1500 
		return RequiredExp
	elseif towerInstance.Level > 45 and towerInstance.Level <= 60 then
		local RequiredExp = 2000 
		return RequiredExp
	elseif towerInstance.Level > 60 and towerInstance.Level <= 100 then
		local RequiredExp = 3600
		return RequiredExp
	end
end

return TowerUtils
