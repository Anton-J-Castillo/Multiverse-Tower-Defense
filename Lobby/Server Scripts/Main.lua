local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local events = ReplicatedStorage:WaitForChild("Events")
local MessageEvent = events:WaitForChild("ShowErrorText")

local database = DataStoreService:GetDataStore("Database7")
local towers = require(ReplicatedStorage.Configs:WaitForChild("TowerInfo"))
local crates = require(ReplicatedStorage.Configs:WaitForChild("CrateShop"))
local towerUtils = require(ReplicatedStorage.TowerModules:WaitForChild("TowerUtils"))

local MAX_SELECTED_TOWERS = 6

local data = {}

-- Load the players data
local function LoadData(player)
	local success = nil
	local playerData = nil
	local attempt = 1

	repeat
		success, playerData = pcall(function()
			return database:GetAsync(player.UserId)
		end)

		attempt += 1
		if not success then
			warn(playerData)
			task.wait()
		end

	until success or attempt == 3

	if success then
		print("Connection success")
		if not playerData then
			print("New player, giving default data")
			playerData = {
				["Coins"] = 500,
				["Orbs"] = 500,
				["SelectedTowers"] = {},
				["OwnedTowers"] = {},
				["Level"] = 1,
				["Experience"] = 0,
				["RequiredExperience"] = 25,
				["Materials"] = {},
				["StageChosen"] = "None",
				["LobbyOwner"] = false,
				["MythicPity"] = 0
			}
		end
		
		print(playerData.Orbs)
		
		if not playerData.Orbs then
			playerData["Orbs"] = 500
		end
						
		data[player.UserId] = playerData
		print(playerData.OwnedTowers)
		
		if not data[player.UserId].Materials["Devil Fruit"] then
			data[player.UserId].Materials["Devil Fruit"] ={
				["Name"] = "Devil Fruit",
				["Amount"] = 0
			}
		end
		
		print(playerData.Materials)
		
		for i, tower in pairs(playerData.OwnedTowers) do
			if tower.Name == "Sonic" then
				tower.Rarity = "Rare"
			end
		end
		for i, tower in pairs(playerData.OwnedTowers) do
			if tower.Name == "Metal Bat" then
				tower.Rarity = "Epic"
			end
		end
		for i, tower in pairs(playerData.OwnedTowers) do
			if tower.Name == "Saitama (Pajamas)" then
				tower.Rarity = "Mythic"
			end
		end
		
		for i, tower in pairs(playerData.OwnedTowers) do
			if tower.Level > 100 then
				tower.Level = 100
			end
		end
						
		while wait() do
			if playerData.Level and playerData.Experience and playerData.RequiredExperience then
				if playerData.Experience >= playerData.RequiredExperience then
					playerData.Experience = playerData.Experience - playerData.RequiredExperience
					playerData.Level += 1
					playerData.RequiredExperience = playerData.Level * 25
				end
			else
				wait(playerData.Level and playerData.Experience and playerData.RequiredExperience)
				
				if playerData.Experience >= playerData.RequiredExperience then
					playerData.Experience = playerData.Experience - playerData.RequiredExperience
					playerData.Level += 1
					playerData.RequiredExperience = playerData.Level * 25
				
					ReplicatedStorage.GuiInteract:FireClient(player)
				end
			end
		end
		
	else
		warn("Unable to get data for player", player.UserId)
		player:Kick("There was a problem getting your data")
	end
end
Players.PlayerAdded:Connect(LoadData)

-- Save the players data
local function SaveData(player)
	if data[player.UserId] then
		local success = nil
		local playerData = nil
		local attempt = 1

		repeat
			success, playerData = pcall(function()
				return database:UpdateAsync(player.UserId, function()
					return data[player.UserId]
				end)
			end)

			attempt += 1
			if not success then
				warn(playerData)
				task.wait()
			end

		until success or attempt == 3

		if success then
			print("Data saved successfully")
		else
			warn("Unable to save data for", player.UserId)
		end
	else
		warn("No session data for", player.UserId)
	end

end
Players.PlayerRemoving:Connect(function(player)
	SaveData(player)
	data[player.UserId] = nil
end)

game:BindToClose(function()
	if not RunService:IsStudio() then
		for index, player in pairs(Players:GetPlayers()) do
			task.spawn(function()
				SaveData(player)
			end)
		end
	else
		print("Shutting down inside studio")
	end
end)

ReplicatedStorage.BuyCrate.OnServerEvent:Connect(function(player, amount, crate, price, chosenCommon, chosenRare, chosenEpic, chosenLegendary, chosenMythic, chosenSecret)
	local playerData = data[player.UserId]
	
	if crates[crate] and playerData then
		if playerData.Coins >= price then
			playerData.Coins -= price
				playerData.MythicPity += 1


			ReplicatedStorage.GuiInteract:FireClient(player)
			
			local chance = math.random(1, 1000)
						
			if chance > 550 and chance <= 1000 and playerData.MythicPity < 200 then
				if towers[chosenCommon] then
					local isDuplicate = false
					local towerGivenDupe = nil

					for i, tower in pairs(playerData.OwnedTowers) do
						if tower.Name == chosenCommon then
							isDuplicate = true
							towerGivenDupe = tower
						end
					end
					
					if isDuplicate == false then
						local tower = towerUtils.CreateTower(chosenCommon, "Common")					
						playerData.OwnedTowers[tower.UUID] = tower 
						print("common")
						print(playerData)
						ReplicatedStorage.BuyCrate:FireClient(player, chosenCommon, "Common", false)
					else
						towerGivenDupe.Duplicates += 1
						ReplicatedStorage.BuyCrate:FireClient(player, chosenCommon, "Common", true)
						if playerData.Materials["Evolution Crystal"] then
							playerData.Materials["Evolution Crystal"].Amount += 25
						else
							playerData.Materials["Evolution Crystal"] = {
								["Name"] = "Evolution Crystal",
								["Amount"] = 0
							}
							playerData.Materials["Evolution Crystal"].Amount += 25
						end
					end
				end
			elseif chance <=550 and chance >250 and playerData.MythicPity < 200 then
				if towers[chosenRare] then
					local isDuplicate = false
					local towerGivenDupe = nil

					for i, tower in pairs(playerData.OwnedTowers) do
						if tower.Name == chosenRare then
							isDuplicate = true
							towerGivenDupe = tower
						end
					end

					if isDuplicate == false then
						local tower = towerUtils.CreateTower(chosenRare, "Rare")					
						playerData.OwnedTowers[tower.UUID] = tower 
						print("rare")
						print(playerData)
						ReplicatedStorage.BuyCrate:FireClient(player, chosenRare, "Rare", false)
					else
						towerGivenDupe.Duplicates += 1
						ReplicatedStorage.BuyCrate:FireClient(player, chosenRare, "Rare", true)
						if playerData.Materials["Evolution Crystal"] then
							playerData.Materials["Evolution Crystal"].Amount += 50
						else
							playerData.Materials["Evolution Crystal"] = {
								["Name"] = "Evolution Crystal",
								["Amount"] = 0
							}
							playerData.Materials["Evolution Crystal"].Amount += 50
						end
					end
				end
			elseif chance <= 250 and chance > 30 and playerData.MythicPity < 200 then
				if towers[chosenEpic] then
					local isDuplicate = false
					local towerGivenDupe = nil

					for i, tower in pairs(playerData.OwnedTowers) do
						if tower.Name == chosenEpic then
							isDuplicate = true
							towerGivenDupe = tower
						end
					end

					if isDuplicate == false then
						local tower = towerUtils.CreateTower(chosenEpic, "Epic")					
						playerData.OwnedTowers[tower.UUID] = tower 
						print("epic")
						print(playerData)
						ReplicatedStorage.BuyCrate:FireClient(player, chosenEpic, "Epic", false)
					else
						towerGivenDupe.Duplicates += 1
						ReplicatedStorage.BuyCrate:FireClient(player, chosenEpic, "Epic", true)
						if playerData.Materials["Evolution Crystal"] then
							playerData.Materials["Evolution Crystal"].Amount += 100
						else
							playerData.Materials["Evolution Crystal"] = {
								["Name"] = "Evolution Crystal",
								["Amount"] = 0
							}
							playerData.Materials["Evolution Crystal"].Amount += 100
						end
					end
				end
			elseif chance <= 30 and chance > 10 and playerData.MythicPity < 200 then
				if towers[chosenLegendary] then
					local isDuplicate = false
					local towerGivenDupe = nil

					for i, tower in pairs(playerData.OwnedTowers) do
						if tower.Name == chosenLegendary then
							isDuplicate = true
							towerGivenDupe = tower
						end
					end

					if isDuplicate == false then
						local tower = towerUtils.CreateTower(chosenLegendary, "Legendary")					
						playerData.OwnedTowers[tower.UUID] = tower 
						print("legendary")
						print(playerData)
						ReplicatedStorage.BuyCrate:FireClient(player, chosenLegendary, "Legendary", false)
					else
						towerGivenDupe.Duplicates += 1
						ReplicatedStorage.BuyCrate:FireClient(player, chosenLegendary, "Legendary", true)
						if playerData.Materials["Evolution Crystal"] then
							playerData.Materials["Evolution Crystal"].Amount += 200
						else
							playerData.Materials["Evolution Crystal"] = {
								["Name"] = "Evolution Crystal",
								["Amount"] = 0
							}
							playerData.Materials["Evolution Crystal"].Amount += 200
						end
					end
				end	
			elseif chance <= 10 and chance > 1 or playerData.MythicPity == 200 then
				if towers[chosenMythic] then
					local isDuplicate = false
					local towerGivenDupe = nil

					for i, tower in pairs(playerData.OwnedTowers) do
						if tower.Name == chosenMythic then
							isDuplicate = true
							towerGivenDupe = tower
						end
					end

					if isDuplicate == false then
						local tower = towerUtils.CreateTower(chosenMythic, "Mythic")					
						playerData.OwnedTowers[tower.UUID] = tower 
						print("mythic")
						print(playerData)
						ReplicatedStorage.BuyCrate:FireClient(player, chosenMythic, "Mythic", false)
					else
						towerGivenDupe.Duplicates += 1
						ReplicatedStorage.BuyCrate:FireClient(player, chosenMythic, "Mythic", true)
						if playerData.Materials["Evolution Crystal"] then
							playerData.Materials["Evolution Crystal"].Amount += 500
						else
							playerData.Materials["Evolution Crystal"] = {
								["Name"] = "Evolution Crystal",
								["Amount"] = 0
							}
							playerData.Materials["Evolution Crystal"].Amount += 500
						end
					end
				end			
			elseif chance == 1 and playerData.MythicPity < 200 then
				if towers[chosenSecret] then
					local isDuplicate = false
					local towerGivenDupe = nil

					for i, tower in pairs(playerData.OwnedTowers) do
						if tower.Name == chosenSecret then
							isDuplicate = true
							towerGivenDupe = tower
						end
					end

					if isDuplicate == false then
						local tower = towerUtils.CreateTower(chosenSecret, "Secret")					
						playerData.OwnedTowers[tower.UUID] = tower 
						print("secret")
						print(playerData)
						ReplicatedStorage.BuyCrate:FireClient(player, chosenSecret, "Secret", false)
					else
						towerGivenDupe.Duplicates += 1
						ReplicatedStorage.BuyCrate:FireClient(player, chosenSecret, "Secret", true)
						if playerData.Materials["Evolution Crystal"] then
							playerData.Materials["Evolution Crystal"].Amount += 1000
						else
							playerData.Materials["Evolution Crystal"] = {
								["Name"] = "Evolution Crystal",
								["Amount"] = 0
							}
							playerData.Materials["Evolution Crystal"].Amount += 1000
						end
					end
				end
			end
			else
				MessageEvent:FireClient(player, "Error", "You Need " .. price .. " Coins to purchase this crate", 3)
				warn("Not Enough Coins")
			end
			
		else
			MessageEvent:FireClient(player, "Error", "You have reached maxed towers", 1)
		end
	
	return playerData
end)


ReplicatedStorage.Events.ChangeMap.OnServerEvent:Connect(function(player, mapName)
	local playerData = data[player.UserId]
	
	playerData.StageChosen = mapName
	playerData.LobbyOwner = true
	
	print(playerData)
	return playerData
end)

ReplicatedStorage.Events.ExitElevator.OnServerEvent:Connect(function(player)
	local playerData = data[player.UserId]
	
	playerData.StageChosen = "None"
	playerData.LobbyOwner = false
	
	print(playerData)
	return playerData
end)

ReplicatedStorage.Events.UpgradeUnit.OnServerEvent:Connect(function(player, towerInstanceE, amountOfOrbs)
	print("Recieved")
	
	local playerData = data[player.UserId]
	local OwnedTowers = playerData.OwnedTowers
	local towerInstance = playerData.OwnedTowers[towerInstanceE.UUID]
	
	if playerData.Orbs >= amountOfOrbs then
		playerData.Orbs -= amountOfOrbs
		
		towerInstance.Level += 1
		
		ReplicatedStorage.Events.FinishedUpgrading:FireClient(player)
		ReplicatedStorage.GuiInteract:FireClient(player)
	end
	
end)

ReplicatedStorage.Events.EvolveUnit.OnServerEvent:Connect(function(player, TowerInfo, EvolutionInfo, PreEvolution, OriginalTower)
	print("Recieved")
	
	local playerData = data[player.UserId]
	local OwnedTowers = playerData.OwnedTowers
	
	if OwnedTowers[PreEvolution.UUID] then

		for i, material in pairs(EvolutionInfo.RequiredMaterials) do
			playerData.Materials[material.Name].Amount -= material.Amount
		end
		
		if EvolutionInfo.RequiredOrbs and playerData.Orbs >= EvolutionInfo.RequiredOrbs then
			playerData.Orbs -= EvolutionInfo.RequiredOrbs
		end
		
		if PreEvolution.Duplicates and PreEvolution.Duplicates >= EvolutionInfo.RequiredDuplicates then
			local evolvedTower = towerUtils.CreateTower(TowerInfo.Name, TowerInfo.Rarity)
			evolvedTower.Level = PreEvolution.Level

			OwnedTowers[evolvedTower.UUID] = evolvedTower

			OwnedTowers[PreEvolution.UUID] = nil
		end
	end
	
	ReplicatedStorage.Events.ShowEvolution:FireClient(player, EvolutionInfo, TowerInfo)
	ReplicatedStorage.GuiInteract:FireClient(player)
end)

ReplicatedStorage.InteractItem.OnServerInvoke = function(player, itemName, status)
	
	ReplicatedStorage.GuiInteract:FireClient(player)
	
	local shopItem = towers[itemName.Name]
	local playerData = data[player.UserId]
	
	local numberOfTowers = 0
	for i, tower in pairs(playerData.SelectedTowers) do
		numberOfTowers += 1
	end

	if shopItem and playerData then
		if status == "Equip" then
			if numberOfTowers + 1 <= 6 then
				playerData.SelectedTowers[itemName.Name] = itemName
			else
				MessageEvent:FireClient(player, "Error", "Unequip A Unit First", 1)
			end
			
			print("equipped")
			return playerData
		else
			local numberOfTowers = 0
			for i, tower in pairs(playerData.SelectedTowers) do
				numberOfTowers += 1
			end
			if numberOfTowers >= 1 then
				playerData.SelectedTowers[itemName.Name] = nil
			end
			print("unequipped")
			return playerData
		end
	
	else
		warn("Tower/player data does not exist")
	end
	
	return false
end

ReplicatedStorage.GetData.OnServerInvoke = function(player)
	return data[player.UserId]
end

ReplicatedStorage.LevelData.GetLevelData.OnServerInvoke = function(player)
	return data[player.UserId]
end
