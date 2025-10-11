local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local database = DataStoreService:GetDataStore("Database7")
local functions = ReplicatedStorage:WaitForChild("Functions")
local events = ReplicatedStorage:WaitForChild("Events")
local getDataFunc = functions:WaitForChild("GetData")
local exitEvent = events:WaitForChild("ExitGame")

local ItemDrop = require(ReplicatedStorage.Configs:WaitForChild("ItemDrops"))
local Modes = require(ReplicatedStorage.Configs:WaitForChild("Modes"))

local loadMapEvent = events:WaitForChild("LoadMap")

local round = require(game.ServerScriptService.Main:WaitForChild("Round"))
local tower = require(game.ServerScriptService.Main:WaitForChild("Tower"))

local MAX_SELECTED_TOWERS = 6

local data = {}
local votes = {}

local info = workspace.Info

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
				["SelectedTowers"] = {},
				["OwnedTowers"] = {},
				["Level"] = 1,
				["Experience"] = 0,
				["RequiredExperience"] = 25,
				["Materials"] = {},
				["StageChosen"] = "",
				["LobbyOwner"] = false,
				["MythicPity"] = 0
			}
		end
		data[player.UserId] = playerData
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
		
		local info = workspace.Info
		
		local Multiplier = Modes[info.Mode.Value].RewardMultipler
		
		print(500 * Multiplier)

		local material = 0
		local flame = 0
		
		local orbs = 0
		local coins = 0
		local exp = 0
		
		if info.Mode.Value ~= "Infinite" then
			orbs = math.round(info.Wave.Value * 5)
			coins = math.round(info.Wave.Value * 5)
			exp = math.round(info.Wave.Value * 2)
		elseif info.Mode.Value == "Infinite" then
			if info.Wave.Value <= 30 then
				orbs = 3 * math.round(info.Wave.Value * 5)
				coins = 3 * math.round(info.Wave.Value * 5)
				exp = 3 * math.round(info.Wave.Value * 2)
			elseif info.Wave.Value > 30 and info.Wave.Value <= 50 then
				orbs = 3 * math.round(info.Wave.Value * 10)
				coins = 3 * math.round(info.Wave.Value * 10)
				exp = 3 * math.round(info.Wave.Value * 4)
			elseif info.Wave.Value > 50 and info.Wave.Value <= 70 then
				orbs = 3 * math.round(info.Wave.Value * 15)
				coins = 3 * math.round(info.Wave.Value * 15)
				exp = 3* math.round(info.Wave.Value * 8)
			else
				orbs = 3 * math.round(info.Wave.Value * 20)
				coins = 3 * math.round(info.Wave.Value * 20)
				exp = 3 * math.round(info.Wave.Value * 16)
			end
		end

		if info.Message.Value == "VICTORY" then
			flame = 50 * Multiplier
			if workspace.Map:FindFirstChildOfClass("Folder").Name == "One Piece" then
				coins = 500 * Multiplier
			elseif workspace.Map:FindFirstChildOfClass("Folder").Name == "Season Game" then
				coins = 750 * Multiplier
			end
			orbs = 250 * Multiplier
			exp = 100 * Multiplier
			material = 1 * Multiplier
		end
		
		print(coins)
		data[player.UserId].Orbs += orbs
		data[player.UserId].Experience += exp
		data[player.UserId].Coins += coins
		data[player.UserId].StageChosen = "None"
		data[player.UserId].LobbyOwner = false
		if data[player.UserId].Materials["Evolution Flame"] then
			data[player.UserId].Materials["Evolution Flame"].Amount += flame
		else
			data[player.UserId].Materials["Evolution Flame"] = {
				["Name"] = "Evolution Flame",
				["Amount"] = 0,
			}
			data[player.UserId].Materials["Evolution Flame"].Amount += flame
		end
				
		if workspace.Map:FindFirstChildOfClass("Folder").Name == "One Piece" then
			ItemDrop.GetItemChance(player, "One Piece", data[player.UserId], material)
		elseif workspace.Map:FindFirstChildOfClass("Folder").Name == "Season Game" then
			ItemDrop.GetItemChance(player, "Season Game", data[player.UserId], material)
		end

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

local function LoadMap(player)
	local mode = toggleVoting()
	
	local playerData = data[player.UserId]
	print(playerData.SelectedTowers)
	local mapFolder = game.ServerStorage.Maps
	
	workspace.Info.Mode.Value = mode
	local newMap = mapFolder:FindFirstChild(playerData.StageChosen):Clone()
	newMap.Parent = workspace.Map
	
	if workspace.SpawnBox:FindFirstChild("Floor") then
		workspace.SpawnBox.Floor:Destroy()
	end

	newMap.Base.Humanoid.HealthChanged:Connect(function(health)
		if health <= 0 then
			info.GameRunning.Value = false
			info.Message.Value = "GAME OVER"
		end
	end)

	return newMap
end

local function StartGame(player)
	local map = LoadMap(player)
		
	for i, playerC in game.Players:GetPlayers() do
		if data[playerC.UserId].LobbyOwner == true then
			local Owner = Instance.new("BoolValue")
			Owner.Name = "LobbyOwner"
			Owner.Value = true
			Owner.Parent = playerC
		end
	end
	
	info.GameRunning.Value = true
	
	for i=10, 0, -1 do
		info.Message.Value = "Game starting in..." .. i
		task.wait(1) 
	end
	
	if info.Mode.Value ~= "Infinite" then
		for wave=1, 25 do
			info.Wave.Value = wave
			info.Message.Value = ""

			round.GetRoundType(map, wave)

			if wave < 25 then
				repeat
					task.wait(1)
				until #workspace.Mobs:GetChildren() == 0 or not info.GameRunning.Value or info.Minutes.Value <= 0 and info.Seconds.Value <= 0

				if info.GameRunning.Value and wave == 25 then
					info.Message.Value = "VICTORY"
				elseif info.GameRunning.Value then
					local reward = 100 * wave
					for i, player in ipairs(Players:GetPlayers()) do
						player.leaderstats.Gold.Value += 100 * wave
					end
					for i, tower in pairs(workspace.Towers:GetChildren()) do
						if tower:FindFirstChild("Config") and tower.Config:FindFirstChild("DamagePerWave") then
							tower.Config.Damage.Value += tower.Config.DamagePerWave.Value

							local attachment = tower.HumanoidRootPart:FindFirstChild("DamageAttachment")
							local billboard = attachment:FindFirstChild("DamageGUI")
							if not billboard then continue end

							if billboard and billboard:FindFirstChild("DamageLabel") then
								if not billboard.DamageLabel then continue end
								billboard.DamageLabel.Text = "+" .. tower.Config.DamagePerWave.Value .. " Damage"
							end

							if billboard and billboard:FindFirstChild("DamageLabel") then
								local Tween = game.TweenService:Create(billboard.DamageLabel, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),{Position = UDim2.new(0, 0, -0.25, 0)})

								billboard.DamageRaise:Play()
								attachment.Particle.Enabled = true
								billboard.DamageLabel.Visible = true
								Tween:Play()
								task.wait(2)
								if billboard:FindFirstChild("DamageLabel") then
									billboard.DamageLabel.Visible = false
									attachment.Particle.Enabled = false
									billboard.DamageLabel.Position = UDim2.new(0,0,0,0)
								end

							end
						end
					end
					info.Message.Value = "Round completion bonus: " .. reward
					task.wait(2)

					for i=5, 0, -1 do
						info.Message.Value = "Next wave starting in..." .. i
						task.wait(1)
					end 
				else
					break
				end
			end

		end
	elseif info.Mode.Value == "Infinite" then
		for wave = 1, 100 do
			info.Wave.Value = wave
			info.Message.Value = ""
			
			round.GetRoundType(map, wave)
			
			if info.GameRunning.Value then
				repeat
					task.wait(1)
				until #workspace.Mobs:GetChildren() == 0 or not info.GameRunning.Value or info.Minutes.Value <= 0 and info.Seconds.Value <= 0
				
				local reward = 50 * wave
				for i, player in ipairs(Players:GetPlayers()) do
					player.leaderstats.Gold.Value += 50 * wave
				end
				for i, tower in pairs(workspace.Towers:GetChildren()) do
					if tower:FindFirstChild("Config") and tower.Config:FindFirstChild("DamagePerWave") then
						tower.Config.Damage.Value += tower.Config.DamagePerWave.Value

						local attachment = tower.HumanoidRootPart:FindFirstChild("DamageAttachment")
						local billboard = attachment:FindFirstChild("DamageGUI")
						if not billboard then continue end

						if billboard and billboard:FindFirstChild("DamageLabel") then
						if not billboard.DamageLabel then continue end
						billboard.DamageLabel.Text = "+" .. tower.Config.DamagePerWave.Value .. " Damage"
					end

					if billboard and billboard:FindFirstChild("DamageLabel") then
						local Tween = game.TweenService:Create(billboard.DamageLabel, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),{Position = UDim2.new(0, 0, -0.25, 0)})

						billboard.DamageRaise:Play()
						attachment.Particle.Enabled = true
						billboard.DamageLabel.Visible = true
						Tween:Play()
						task.wait(2)
						if billboard:FindFirstChild("DamageLabel") then
							billboard.DamageLabel.Visible = false
							attachment.Particle.Enabled = false
							billboard.DamageLabel.Position = UDim2.new(0,0,0,0)
						end

					end
				end
			end
			info.Message.Value = "Round completion bonus: " .. reward
			task.wait(2)

			for i=5, 0, -1 do
				info.Message.Value = "Next wave starting in..." .. i
				task.wait(1)
			end 
		else
			break
		end
	end
	end
end
	
function toggleVoting()
	local Modes = require(ReplicatedStorage.Configs:WaitForChild("Modes"))
	votes = {}
	for i, mode in pairs(Modes) do
		votes[mode.Name] = {}
	end

	info.Voting.Value = true

	for i=10, 1, -1 do
		info.Message.Value = "Mode voting (" .. i .. ")"
		task.wait(1)
	end

	local winVote = nil
	local winScore = 0
	for name, map in pairs(votes) do
		if #map > winScore then
			winScore = #map
			winVote = name
		end
	end

	if not winVote then
		winVote = Modes.Normal.Name
	end

	info.Voting.Value = false

	return winVote
end

local function ProcessVote(player, vote)

	for name, mapVotes in pairs(votes) do
		local oldVote = table.find(mapVotes, player.UserId)
		if oldVote then
			table.remove(mapVotes, oldVote)
			print("Old vote found", oldVote)
			break
		end
	end

	print("Processed vote for", vote)
	table.insert(votes[vote], player.UserId)

	events:WaitForChild("UpdateVoteCount"):FireAllClients(votes)
end
events:WaitForChild("VoteForMode").OnServerEvent:Connect(function(player, mode)
	ProcessVote(player, mode)
end)

function towerSpawn(player, name, cframe, towerType, previous)
	local allowToSpawn = tower.CheckSpawn(player, name, previous)

	if allowToSpawn then

		local newTower
		local oldMode = nil
		if previous then
			oldMode = previous.Config.TargetMode.Value 
			previous:Destroy()
			newTower = ReplicatedStorage.Towers.Upgrades[towerType][name]:Clone()
		else
			newTower = ReplicatedStorage.Towers[name]:Clone()
			player.PlacedTowers:FindFirstChild(name .. "s").Value += 1
		end

		local ownerValue = Instance.new("StringValue")
		ownerValue.Name = "Owner"
		ownerValue.Value = player.Name
		ownerValue.Parent = newTower.Config
		
		local towerFromData = nil

		for i, tower in pairs(data[player.UserId].SelectedTowers) do
			if newTower.Config.Type.Value == tower.Name then
				towerFromData = tower
			end
		end
		
		if newTower.Config then
			if towerFromData.Level > 1 then
				local Multiplier = (0.01 * towerFromData.Level) + 1
				
				newTower.Config.Damage.Value *= Multiplier
				newTower.Config.Damage.Value = math.ceil(newTower.Config.Damage.Value * 10) / 10
				if newTower.Config:FindFirstChild("Farm") then
					newTower.Config.Cash.Value *= Multiplier
					newTower.Config.Cash.Value = math.ceil(newTower.Config.Damage.Value * 10) / 10
				end
			else
				local Multipler = 1
			end
		end
		
		if workspace.Info.Speed.Value == 2 then
			newTower.Config.Cooldown.Value = newTower.Config.Cooldown.Value / 2
		end
		
		local targetMode = Instance.new("StringValue")
		targetMode.Name = "TargetMode"
		targetMode.Value = oldMode or "First"
		targetMode.Parent = newTower.Config

		newTower.HumanoidRootPart.CFrame = cframe
		newTower.Parent = workspace.Towers
		tower.Optimize(newTower)

		for i, object in ipairs(newTower:GetDescendants()) do
			if object:IsA("BasePart") then
				object.CollisionGroup = "Tower"
			end
		end

		local height = (newTower.PrimaryPart.Size.Y / 2) + newTower.LeftUpperLeg.Size.Y
		local offset = Vector3.new(0, -height, 0)

		local box = Instance.new("Part")
		box.Name = "Boundary"
		box.Shape = Enum.PartType.Block
		box.Transparency = 1
		box.BrickColor = BrickColor.new("Persimmon")
		box.Size = Vector3.new(newTower.Config.BoundarySize.Value, 0.3, newTower.Config.BoundarySize.Value)
		box.Material = Enum.Material.Neon
		box.TopSurface = Enum.SurfaceType.Smooth
		box.BottomSurface = Enum.SurfaceType.Smooth
		box.Position = newTower.PrimaryPart.Position + offset
		box.CanCollide = false
		box.CanQuery = true
		box.Parent = newTower
		box.Anchored = true

		player.leaderstats.Gold.Value -= newTower.Config.Price.Value

		if newTower:FindFirstChild("Config") and newTower.Config:FindFirstChild("AOE") then
			coroutine.wrap(tower.AOEFindTargets)(newTower, player)
		elseif newTower:FindFirstChild("Config") and newTower.Config:FindFirstChild("Farm") then
			coroutine.wrap(tower.Farm)(newTower, player)
		elseif newTower:FindFirstChild("Config") and newTower.Config:FindFirstChild("Support") then
			coroutine.wrap(tower.Support)(newTower, player)
		elseif newTower:FindFirstChild("Config") and not newTower.Config:FindFirstChild("SpawnTower") then
			coroutine.wrap(tower.Attack)(newTower, player)
		end

		return newTower
	else
		warn("Requested tower does not exist:", name)
		return false
	end
end
ReplicatedStorage.Functions.SpawnTower.OnServerInvoke = towerSpawn

ReplicatedStorage.Events.UpdateTowerID.OnServerEvent:Connect(function(player, towerSent)
	local towerFromData = nil
	
	for i, tower in pairs(data[player.UserId].OwnedTowers) do
		if towerSent.Config.Type.Value == tower.Name then
			towerFromData = tower
		end
	end
	
	local TowerID = Instance.new("StringValue")
	TowerID.Parent = towerSent.Config
	TowerID.Value = towerFromData.UUID
	TowerID.Name = "UUID"
end)

ReplicatedStorage.Events.SpeedUp.OnServerEvent:Connect(function(player, request)
	local playerData = data[player.UserId]
	
	if playerData.LobbyOwner == true then
		if request == "SpeedUp" then
			info.Speed.Value = 2
			for i, tower in pairs(workspace.Towers:GetChildren()) do
				if tower:FindFirstChild("Config") then
					tower.Config.Cooldown.Value = tower.Config.Cooldown.Value / 2
				end
			end
			
			for i, mob in pairs(workspace.Mobs:GetChildren()) do
				if mob:FindFirstChild("Humanoid") then
					mob.Humanoid.WalkSpeed = (mob.Humanoid.WalkSpeed / 2) * 3
				end
			end
		elseif request == "SlowDown" then
			info.Speed.Value = 1
			for i, tower in pairs(workspace.Towers:GetChildren()) do
				if tower:FindFirstChild("Config") then
					tower.Config.Cooldown.Value = tower.Config.Cooldown.Value  * 2
				end
			end

			for i, mob in pairs(workspace.Mobs:GetChildren()) do
				if mob:FindFirstChild("Humanoid") then
					mob.Humanoid.WalkSpeed = (mob.Humanoid.WalkSpeed / 3) * 2
				end
			end
			
		end
	end
	
end)

exitEvent.OnServerEvent:Connect(function(player)
	SaveData(player)
	data[player.UserId] = nil
end)

loadMapEvent.OnServerEvent:Connect(function(player)
	if not info.GameRunning.Value then
		StartGame(player)
	end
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

getDataFunc.OnServerInvoke = function(player)
	return data[player.UserId]
end


