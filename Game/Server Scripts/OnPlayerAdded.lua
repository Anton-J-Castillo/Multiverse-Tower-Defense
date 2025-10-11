local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")

Players.PlayerAdded:Connect(function(player)
	
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	
	local gold = Instance.new("IntValue")
	gold.Name = "Gold"
	gold.Value = 85000000
	gold.Parent = leaderstats
	
	local damage = Instance.new("IntValue")
	damage.Name = "Damage"
	damage.Parent = leaderstats
	
	local placedTowers = Instance.new("Folder")
	placedTowers.Name = "PlacedTowers"
	placedTowers.Parent = player
	
	local info = Instance.new("Folder")
	info.Name = "GameInfo"
	info.Parent = player
	
	local isAutoSkipping = Instance.new("BoolValue")
	isAutoSkipping.Name = "AutoSkipping"
	isAutoSkipping.Parent = info
	
	game.ReplicatedStorage.Events.ChangeAutoskip.OnServerEvent:Connect(function(PlayerChange, On)
		if On == true then
			PlayerChange:FindFirstChild("GameInfo").AutoSkipping.Value = true
		elseif On == false then
			PlayerChange:FindFirstChild("GameInfo").AutoSkipping.Value = false
		end
	end)
	
	local showVFX = Instance.new("BoolValue")
	showVFX.Name = "ShowVFX"
	showVFX.Parent = info
	
	for i, v in pairs(game.ReplicatedStorage.Towers:GetChildren()) do
		if not v:IsA("Folder") then
			local Towers = Instance.new("NumberValue")
			Towers.Name = v.Name .. "s"
			Towers.Value = 0
			Towers.Parent = placedTowers
		end
	end
	
	player.CharacterAppearanceLoaded:Connect(function(character)
		for i, object in ipairs(character:GetDescendants()) do
			if object:IsA("BasePart") then
				object.CollisionGroup = "Player"
			end
		end
	end)
end)