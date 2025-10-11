local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketPlaceService = game:GetService("MarketplaceService")
local BadgeService = game:GetService("BadgeService")
local towers = require(ReplicatedStorage.Configs:WaitForChild("TowerInfo"))
local crates = require(ReplicatedStorage.Configs:WaitForChild("CrateShop"))
local towerGenerator = require(ReplicatedStorage:WaitForChild("TowerGenerator"))

local getDataFunc = ReplicatedStorage:WaitForChild("GetData")
local interactItemFunc = ReplicatedStorage:WaitForChild("InteractItem")

local gui = script.Parent
local exit = gui.Shop.Exit
local itemsFrame = gui.Shop.ScrollingFrame
local template = gui.Shop.ScrollingFrame.TemplateButton
local chanceTemplate = gui.Shop.Info.Chances.ChanceTemplate
local RewardFrame = gui.RewardFrame

local Badges = game:GetService("BadgeService")
local players = game:GetService("Players")
local player = players.LocalPlayer
local HasBadge = Badges.UserHasBadgeAsync

local debounce = false

local playerData = {}

local function toggleShop()
	gui.Shop.Visible = not gui.Shop.Visible
	if gui.Container.Visible then
		gui.Container.Visible = false
	end
	if gui.Materials.Visible then
		gui.Materials.Visible = false
	end
	if gui.Shop.Visible then
		playerData = getDataFunc:InvokeServer()
		updateItems()
	end
end

local function SelectTower(crateName, cratePrice, crateImage, commons, rares, epics, legendaries, mythics, secrets)

	
	local InfoFrame = gui.Shop.Info
	
	for i, obj in pairs(InfoFrame.Chances:GetChildren()) do
		if obj:IsA("Frame") and obj.Name ~= "ChanceTemplate" then
			obj:Destroy()
		end
	end

	InfoFrame.CrateName.Text = crateName
	InfoFrame.Buy.Text = "Buy (" .. cratePrice .. "G)"
	InfoFrame.Buy10.Text = "Buy 10X (" .. cratePrice * 10 .. "G)"

	InfoFrame.ImageLabel.Image = crateImage
	
	for i, common in pairs(crates[crateName].Commons) do		
		local NewChance = chanceTemplate:Clone()
		NewChance.Visible = true
		NewChance.Parent = InfoFrame.Chances
		NewChance.Name = common
		
		NewChance.TextLabel.Text = common .. ":45%" 
	end
	for i, rare in pairs(crates[crateName].Rares) do		
		local NewChance = chanceTemplate:Clone()
		NewChance.Visible = true
		NewChance.Parent = InfoFrame.Chances
		NewChance.Name = rare

		NewChance.TextLabel.Text = rare .. ":30%" 
	end
	for i, epic in pairs(crates[crateName].Epics) do		
		local NewChance = chanceTemplate:Clone()
		NewChance.Visible = true
		NewChance.Parent = InfoFrame.Chances
		NewChance.Name = epic

		NewChance.TextLabel.Text = epic .. ":20%" 
	end
	for i, legendary in pairs(crates[crateName].Legendaries) do		
		local NewChance = chanceTemplate:Clone()
		NewChance.Visible = true
		NewChance.Parent = InfoFrame.Chances
		NewChance.Name = legendary

		NewChance.TextLabel.Text = legendary .. ":4%" 
	end
	for i, mythic in pairs(crates[crateName].Mythics) do		
		local NewChance = chanceTemplate:Clone()
		NewChance.Visible = true
		NewChance.Parent = InfoFrame.Chances
		NewChance.Name = mythic

		NewChance.TextLabel.Text = mythic .. ":0.9%" 
	end

	InfoFrame.Buy.Activated:Connect(function()
		if not debounce then
			debounce = true
			
			local towerAmount = 0
			for i, tower in pairs(playerData.OwnedTowers) do
				towerAmount += 1
			end
							
				local chosenCommon = commons[math.random(1, #commons)]
				local chosenRare = rares[math.random(1, #rares)]
				local chosenEpic = epics[math.random(1, #epics)]
				local chosenLegendary = legendaries[math.random(1, #legendaries)]
				local chosenMythic = mythics[math.random(1, #mythics)]
				local chosenSecret = secrets[math.random(1, #secrets)]
				
				ReplicatedStorage.BuyCrate:FireServer(towerAmount,crateName, cratePrice, chosenCommon, chosenRare, chosenEpic, chosenLegendary, chosenMythic, chosenSecret)
								
				ReplicatedStorage.BuyCrate.OnClientEvent:Connect(function(towerName, Rarity, IsDuplicate)
				if towers[towerName] then
					if IsDuplicate == false then
						local newReward = RewardFrame:Clone()
						newReward.Parent = gui

						local towerModel = ReplicatedStorage.Towers:FindFirstChild(towerName)

						local TowerTemplate = towerModel:Clone()
						TowerTemplate.Parent = newReward.ViewportFrame.WorldModel
						local Camera = Instance.new("Camera")
						Camera.Parent = newReward.ViewportFrame
						newReward.ViewportFrame.CurrentCamera = Camera

						Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

						Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

						gui.Shop.Visible = false

						newReward.Visible = true

						newReward.TowerName.Text = towerName
						newReward.TowerRarity.Text = Rarity
						newReward.TowerName.TextColor3 = towerGenerator.GenerateColor(Rarity)
						newReward.TowerRarity.TextColor3 = towerGenerator.GenerateColor(Rarity)
						newReward.Duplicate.Visible = false

						wait(1)

						newReward:Destroy()
					else
						local newReward = RewardFrame:Clone()
						newReward.Parent = gui

						local towerModel = ReplicatedStorage.Towers:FindFirstChild(towerName)

						local TowerTemplate = towerModel:Clone()
						TowerTemplate.Parent = newReward.ViewportFrame.WorldModel
						local Camera = Instance.new("Camera")
						Camera.Parent = newReward.ViewportFrame
						newReward.ViewportFrame.CurrentCamera = Camera

						Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

						Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

						gui.Shop.Visible = false

						newReward.Visible = true

						newReward.TowerName.Text = towerName
						newReward.TowerRarity.Text = Rarity
						newReward.TowerName.TextColor3 = towerGenerator.GenerateColor(Rarity)
						newReward.TowerRarity.TextColor3 = towerGenerator.GenerateColor(Rarity)
						newReward.Duplicate.Visible = true

						wait(1)

						newReward:Destroy()
					end
					end
				end)
			
			wait(1)
			debounce = false
		end
	end)
	InfoFrame.Buy10.Activated:Connect(function()
		if not debounce then
			debounce = true
			local towerAmount = 0
			for i, tower in pairs(playerData.OwnedTowers) do
				towerAmount += 1
			end

				for i = 1, 10 do
					wait(1)
					local chosenCommon = commons[math.random(1, #commons)]
					local chosenRare = rares[math.random(1, #rares)]
					local chosenEpic = epics[math.random(1, #epics)]
					local chosenLegendary = legendaries[math.random(1, #legendaries)]
					local chosenMythic = mythics[math.random(1, #mythics)]
					local chosenSecret = secrets[math.random(1, #secrets)]
										
					ReplicatedStorage.BuyCrate:FireServer(towerAmount,crateName, cratePrice, chosenCommon, chosenRare, chosenEpic, chosenLegendary, chosenMythic, chosenSecret)
					
					towerAmount += 1
										
				ReplicatedStorage.BuyCrate.OnClientEvent:Connect(function(towerName, Rarity)

						if towers[towerName] then
							local newReward = RewardFrame:Clone()
							newReward.Parent = gui

						local towerModel = ReplicatedStorage.Towers:FindFirstChild(towerName)

							local TowerTemplate = towerModel:Clone()
							TowerTemplate.Parent = newReward.ViewportFrame.WorldModel
							local Camera = Instance.new("Camera")
							Camera.Parent = newReward.ViewportFrame
							newReward.ViewportFrame.CurrentCamera = Camera

							Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

							Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

							gui.Shop.Visible = false

							newReward.Visible = true

							newReward.TowerName.Text = towerName
							newReward.TowerRarity.Text = Rarity
							newReward.TowerName.TextColor3 = towerGenerator.GenerateColor(Rarity)
							newReward.TowerRarity.TextColor3 = towerGenerator.GenerateColor(Rarity)

							wait(1)

							newReward:Destroy()
						end
					end)
					
				end
				

			wait(1)
			debounce = false
		end
	end)
end

function updateItems()	
	for i, crate in pairs(crates) do
		local oldButton = itemsFrame:FindFirstChild(crate.Name)
		if oldButton then
			oldButton:Destroy()
		end
		
		local amountOfTowers = 0

		for i, tower in pairs(playerData.OwnedTowers) do
			amountOfTowers += 1
		end
		
		local MythicPity = gui.Shop.Pity
		MythicPity.Text = "Mythic Pity: " .. playerData.MythicPity .. "/ 200"

		local newButton = template:Clone()
		newButton.Name = crate.Name
		newButton.Parent = gui.Shop.ScrollingFrame
		newButton.Visible = true
		newButton.CrateName.Text = crate.Name
		newButton.ImageLabel.Image = crate.Image
		
		if playerData.Level >= crate.Level then
			newButton.Locked.Visible = false
		else
			newButton.Locked.Visible = true
			newButton.Locked.TextLabel.Text = "Level Required: " .. crate.Level
		end
		
		if playerData.Level >= crate.Level then
			newButton.Activated:Connect(function()
				SelectTower(crate.Name, crate.Price, crate.Image, crate.Commons, crate.Rares, crate.Epics, crate.Legendaries, crate.Mythics, crate.Secrets)
			end)
		end
		
	end
end

local function setupShop()
	script.Parent.Side.Shop.Activated:Connect(toggleShop)

	exit.Activated:Connect(toggleShop)
end

setupShop()