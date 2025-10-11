local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketPlaceService = game:GetService("MarketplaceService")
local BadgeService = game:GetService("BadgeService")
local towers = require(ReplicatedStorage.Configs:WaitForChild("TowerInfo"))
local towerGenerator = require(ReplicatedStorage:WaitForChild("TowerGenerator"))
local towerUtils = require(ReplicatedStorage.TowerModules:WaitForChild("TowerUtils"))

local getDataFunc = ReplicatedStorage:WaitForChild("GetData")
local interactItemFunc = ReplicatedStorage:WaitForChild("InteractItem")

local gui = script.Parent
local exit = gui.Evolution.Exit
local itemsFrame = gui.Evolution.ScrollingFrame
local info = gui.Evolution.Info
local template = gui.Evolution.ScrollingFrame.TemplateButton

local searchBar = gui.Evolution.SearchBar

local Badges = game:GetService("BadgeService")
local players = game:GetService("Players")
local player = players.LocalPlayer
local HasBadge = Badges.UserHasBadgeAsync

local debounce = false
local buttonDebounce = false

local playerData = {}

local towerInfo = require(ReplicatedStorage.Configs:WaitForChild("TowerInfo"))
local evolutionInfo = require(ReplicatedStorage.Configs:WaitForChild("Evolution"))
local MaterialConfig = require(ReplicatedStorage.Configs:WaitForChild("Materials"))

local function setAnimation(object, animName)
	local humanoid = object:WaitForChild("Humanoid")
	local animationsFolder = object:WaitForChild("Animations")

	if humanoid and animationsFolder then
		local animationObject = animationsFolder:WaitForChild(animName)

		if animationObject then
			local animator = humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid)

			local playingTracks = animator:GetPlayingAnimationTracks()
			for i, track in pairs(playingTracks) do 
				if track.Name == animName then
					return track
				end
			end

			local animationTrack = animator:LoadAnimation(animationObject)
			return animationTrack
		end
	end
end


local function playAnimation(object, animName)
	local animationTrack = setAnimation(object, animName)

	if animationTrack then
		animationTrack:Play()
	else
		warn("Animation track does not exist")
		return
	end
end


local function updateResults()
	local search = string.lower(searchBar.Text)
	for i, v in pairs(itemsFrame:GetChildren()) do
		if v:IsA("GuiButton") and v.Name ~= "TemplateButton" then
			if search ~= "" then
				local item = string.lower(v.TowerName.Text)
				if string.find(item, search) then
					v.Visible = true
				else
					v.Visible = false
				end
			else
				v.Visible = true
			end
		end
	end
end

function SelectItem(Tower, EvolvedInfo, PreEvolution, OriginalTower)
	playerData = getDataFunc:InvokeServer()
	
	local TowersSelected = {}

	for i, tower in pairs(playerData.SelectedTowers) do
		table.insert(TowersSelected, tower.UUID)
	end
	
	for i, oldMaterial in pairs(gui.Evolution.Materials:GetChildren()) do
		if oldMaterial:IsA("TextButton") and oldMaterial.Name ~= "TemplateButton" then
			oldMaterial:Destroy()
		end
	end
	
	local amountOfRequirements = 0
	for i, requirement in pairs(EvolvedInfo.RequiredMaterials) do
		amountOfRequirements += 1
	end
	local OrbRequirementMet = false
	local DuplicateRequirementMet = false
	
	print(playerData.Materials)
	
	print(amountOfRequirements)
	
	local metRequirements = 0
	
	for i, material in pairs(EvolvedInfo.RequiredMaterials) do	
	
		local materialInfo = MaterialConfig[material.Name]
		
		local newButton = gui.Evolution.Materials.TemplateButton:Clone()
		newButton.Parent = gui.Evolution.Materials
		newButton.Visible = true
		newButton.Name = material.Name
		newButton.MaterialName.Text = material.Name
		newButton.ImageLabel.Image = materialInfo.Image
		if playerData.Materials[material.Name] then
			newButton.RequiredAmount.Text = playerData.Materials[material.Name].Amount .. "/" .. material.Amount
			if playerData.Materials[material.Name].Amount >= material.Amount then
				metRequirements += 1
			end
			if playerData.Materials[material.Name].Amount > material.Amount then
				newButton.Progress.Percentage:TweenSize(UDim2.new(1, 0, 1, 0))
			else
				newButton.Progress.Percentage:TweenSize(UDim2.new(playerData.Materials[material.Name].Amount / material.Amount, 0, 1, 0))
			end
		else
			newButton.RequiredAmount.Text = "0/" .. material.Amount
			newButton.Progress.Percentage:TweenSize(UDim2.new(0 / material.Amount, 0, 1, 0))
		end		
		
	end
	if EvolvedInfo.RequiredOrbs then
		local newButton = gui.Evolution.Materials.TemplateButton:Clone()
		newButton.Parent = gui.Evolution.Materials
		newButton.Visible = true
		newButton.Name = "Orbs"
		newButton.MaterialName.Text = "Orbs"
		newButton.ImageLabel.Image = "rbxassetid://17812177979"
		
		if playerData.Orbs then
			newButton.RequiredAmount.Text = playerData.Orbs .. "/" .. EvolvedInfo.RequiredOrbs
			if playerData.Orbs >= EvolvedInfo.RequiredOrbs then
				OrbRequirementMet = true
			end
			if playerData.Orbs > EvolvedInfo.RequiredOrbs then
				newButton.Progress.Percentage:TweenSize(UDim2.new(1, 0, 1, 0))
			else
				newButton.Progress.Percentage:TweenSize(UDim2.new(playerData.Orbs / EvolvedInfo.RequiredOrbs, 0, 1, 0))
			end
		else
			newButton.RequiredAmount.Text = "0/" .. EvolvedInfo.RequiredOrbs
			newButton.Progress.Percentage:TweenSize(UDim2.new(0 / EvolvedInfo.RequiredOrbs, 0, 1, 0))
		end		

	end
	
	if EvolvedInfo.RequiredDuplicates then
		local newButton = gui.Evolution.Materials.TemplateButton:Clone()
		newButton.Parent = gui.Evolution.Materials
		newButton.Visible = true
		newButton.Name = "Duplicates"
		newButton.MaterialName.Text = "Duplicates"
		newButton.ImageLabel.Image = "rbxassetid://17823597044"

		if OriginalTower.Duplicates then
			newButton.RequiredAmount.Text = OriginalTower.Duplicates .. "/" .. EvolvedInfo.RequiredDuplicates
			if OriginalTower.Duplicates >= EvolvedInfo.RequiredDuplicates then
				DuplicateRequirementMet = true
			end
			if OriginalTower.Duplicates > EvolvedInfo.RequiredDuplicates then
				newButton.Progress.Percentage:TweenSize(UDim2.new(1, 0, 1, 0))
			else
				newButton.Progress.Percentage:TweenSize(UDim2.new(OriginalTower.Duplicates / EvolvedInfo.RequiredDuplicates, 0, 1, 0))
			end
		else
			newButton.RequiredAmount.Text = "0/" .. EvolvedInfo.RequiredDuplicates
			newButton.Progress.Percentage:TweenSize(UDim2.new(0 / EvolvedInfo.RequiredDuplicates, 0, 1, 0))
		end		

	end
	
	print(metRequirements)
		
	gui.Evolution.Info.TowerName.Text = towerInfo[PreEvolution.Name].Name
	gui.Evolution.Info.TowerRarity.Text = towerInfo[PreEvolution.Name].Rarity
	
	gui.Evolution.Info.EvolvedTowerName.Text = towerInfo[EvolvedInfo.Name].Name
	gui.Evolution.Info.EvolvedTowerRarity.Text = towerInfo[EvolvedInfo.Name].Rarity
	
	local OldViewport = info:FindFirstChild(PreEvolution.Name)
	if OldViewport then
		OldViewport:Destroy()
	end
	local OldEvoport = info:FindFirstChild(EvolvedInfo.Name)
	if OldEvoport then
		OldEvoport:Destroy()
	end
	
	local viewPort = info.ViewportCharacter:Clone()
	viewPort.Parent = info
	viewPort.Name = PreEvolution.Name
	viewPort.Visible = true
	
	local towerModel = ReplicatedStorage.Towers:FindFirstChild(towerInfo[PreEvolution.Name].Name)

	local TowerTemplate = towerModel:Clone()
	TowerTemplate.Parent = viewPort.WorldModel
	local Camera = Instance.new("Camera")
	Camera.Parent = viewPort
	viewPort.CurrentCamera = Camera

	Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

	Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

	playAnimation(TowerTemplate, "Idle")
	
	local evolvedViewport = info.EvolvedFrame:Clone()
	evolvedViewport.Parent = info
	evolvedViewport.Name = EvolvedInfo.Name
	evolvedViewport.Visible = true
	
	local evolvedTowerModel = ReplicatedStorage.Towers:FindFirstChild(Tower.Name)

	local EvolvedTowerTemplate = evolvedTowerModel:Clone()
	EvolvedTowerTemplate.Parent = evolvedViewport.WorldModel
	local EvolvedCamera = Instance.new("Camera")
	EvolvedCamera.Parent = evolvedViewport
	evolvedViewport.CurrentCamera = EvolvedCamera

	EvolvedCamera.CFrame = CFrame.new(EvolvedTowerTemplate.PrimaryPart.Position + EvolvedTowerTemplate.PrimaryPart.CFrame.LookVector * 1, EvolvedTowerTemplate.PrimaryPart.Position)

	EvolvedCamera.CFrame = EvolvedTowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

	playAnimation(EvolvedTowerTemplate, "Idle")
	
	info.Evolve.Activated:Connect(function()
		if not buttonDebounce then
			buttonDebounce = true
			
			if metRequirements == amountOfRequirements and OrbRequirementMet == true then
				if not table.find(TowersSelected, PreEvolution.UUID) then
					ReplicatedStorage.Events.EvolveUnit:FireServer(Tower,EvolvedInfo, PreEvolution, OriginalTower)
					gui.Evolution.Visible = false
					debounce = false
					
					ReplicatedStorage.Events.ShowEvolution.OnClientEvent:Connect(function(EvolutionInfo, Tower)
						local newReward = gui.RewardFrame:Clone()
						newReward.Parent = gui

						newReward.TowerName.Text = Tower.Name
						newReward.TowerRarity.Text = Tower.Rarity
						newReward.TowerName.TextColor3 = towerGenerator.GenerateColor(Tower.Rarity)
						newReward.TowerRarity.TextColor3 = towerGenerator.GenerateColor(Tower.Rarity)
						newReward.Duplicate.Visible = false

						local towerModel = ReplicatedStorage.Towers:FindFirstChild(Tower.Name)

						local TowerTemplate = towerModel:Clone()
						TowerTemplate.Parent = newReward.ViewportFrame.WorldModel
						local Camera = Instance.new("Camera")
						Camera.Parent = newReward.ViewportFrame
						newReward.ViewportFrame.CurrentCamera = Camera

						Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

						Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

						newReward.Visible = true

						wait(2)

						newReward.Visible = false
					end)
				else
					gui.MessageFrame.MessageText.Text = "Unequip " .. PreEvolution.Name .. " first"
					gui.MessageFrame.MessageText.TextColor3 = Color3.fromRGB(255, 0, 0)

					gui.MessageFrame.MessageText.Visible = true

					wait(1)

					gui.MessageFrame.MessageText.Visible = false
				end
			else
				gui.MessageFrame.MessageText.Text = "You need more materials"
				gui.MessageFrame.MessageText.TextColor3 = Color3.fromRGB(255, 0, 0)
				
				gui.MessageFrame.MessageText.Visible = true
				
				wait(1)
				
				gui.MessageFrame.MessageText.Visible = false
			end
			
			wait(1)
			
			buttonDebounce = false
		end
	end)
end

function updateEvolutions(playerTouched)
	playerData = getDataFunc:InvokeServer(playerTouched)
	
	info.Visible = false
	gui.Evolution.Materials.Visible = false
	
	for i, Evolution in pairs(evolutionInfo) do
		local AlreadyOwned = false
		local OwnedTower = false
		local preEvolution = "None"
		local OriginalTower = "None"

		for i, tower in pairs(playerData.OwnedTowers) do
			if tower.Name == Evolution.Name then
				AlreadyOwned = true
			end
		end
		
		if not gui.Evolution.ScrollingFrame:FindFirstChild(Evolution.Name) and AlreadyOwned ~= true then
			for i, towerOwn in pairs(playerData.OwnedTowers) do
				if towerOwn.Name == Evolution.PreEvolution then
					OwnedTower = true
					preEvolution = towerOwn
				end
			end
			for i, towerOwned in pairs(playerData.OwnedTowers) do
				if towerOwned.Name == Evolution.OriginalTower then
					OwnedTower = true
					OriginalTower = towerOwned
				end
			end

			if OwnedTower == true then
				local newButton = template:Clone()
				newButton.TowerName.Text = Evolution.Name
				newButton.Name = Evolution.Name
				newButton.Parent = gui.Evolution.ScrollingFrame
				newButton.Visible = true

				local towerInstance = towerInfo[Evolution.Name] 

				local Model = ReplicatedStorage.Towers[towerInstance.Name]

				local TowerTemplate = Model:Clone()
				TowerTemplate.Parent = newButton.Viewport.WorldModel

				local Camera = Instance.new("Camera")
				Camera.Parent = newButton.Viewport
				newButton.Viewport.CurrentCamera = Camera

				Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

				Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)

				playAnimation(TowerTemplate, "Idle")
				
				newButton.Activated:Connect(function()
					SelectItem(towerInstance, Evolution, preEvolution, OriginalTower)
					info.Visible = true
					gui.Evolution.Materials.Visible = true
					
					print(preEvolution)
				end)
			end

		end
	end
	
end

local function toggleShop(hit)
	
	local playerTouched = game.Players:GetPlayerFromCharacter(hit.Parent)
	print(playerTouched.Name)
	
	if playerTouched:FindFirstChild("PlayerGui") then
		playerTouched.PlayerGui.MainGui.Evolution.Visible = true
		if gui.Shop.Visible then
			gui.Shop.Visible = false
		end
		if gui.Materials.Visible then
			gui.Materials.Visible = false
		end
		if gui.Container.Visible then
			gui.Container.Visible = false
		end
		if gui.Evolution.Visible then
			playerData = getDataFunc:InvokeServer()
			updateEvolutions(playerTouched)
		end
	end
	

	
end

workspace.Map.EvolutionMachine.Hitbox.Touched:Connect(function(hit)
	if not debounce then
		debounce = true
		
		toggleShop(hit)
		
		wait(1)
		
		debounce = false
	end
end)


local function setupShop()
	
	exit.Activated:Connect(function()
		gui.Evolution.Visible = false
		
		debounce = false
	end)
end

searchBar.Changed:Connect(updateResults)

setupShop()
