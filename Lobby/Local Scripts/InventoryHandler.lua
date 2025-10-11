local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketPlaceService = game:GetService("MarketplaceService")
local BadgeService = game:GetService("BadgeService")
local towers = require(ReplicatedStorage.Configs:WaitForChild("TowerInfo"))
local towerGenerator = require(ReplicatedStorage:WaitForChild("TowerGenerator"))
local towerUtils = require(ReplicatedStorage.TowerModules:WaitForChild("TowerUtils"))

local getDataFunc = ReplicatedStorage:WaitForChild("GetData")
local interactItemFunc = ReplicatedStorage:WaitForChild("InteractItem")

local gui = script.Parent
local exit = gui.Container.Exit
local itemsFrame = gui.Container.ScrollingFrame
local info = gui.Container.Info
local template = gui.Container.ScrollingFrame.TemplateButton

local searchBar = gui.Container.SearchBar

local Badges = game:GetService("BadgeService")
local players = game:GetService("Players")
local player = players.LocalPlayer
local HasBadge = Badges.UserHasBadgeAsync

local debounce = false

local playerData = {}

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

local function interactItem(itemName)
	if not playerData.SelectedTowers[itemName.Name] then
		local Status = "Equip"
		local data = interactItemFunc:InvokeServer(itemName, Status)
		if data then
			playerData = data
			updateItems()
		end
	else
		local Status = "Unequip"
		local data = interactItemFunc:InvokeServer(itemName, Status)
		if data then
			playerData = data
			updateItems()
		end
	end
end

local function SelectTower(towerInstance,towerUUID, towerName, towerRarity)
	playerData = getDataFunc:InvokeServer()
	
	local towersSelected = {}
	for i, tower in pairs(playerData.SelectedTowers) do
		table.insert(towersSelected, tower.UUID)
	end
	
	local InfoFrame = gui.Container.Info
	
	local oldFram = InfoFrame:FindFirstChild(towerName)
	if oldFram then
		oldFram:Destroy()
	end
	
	if playerData.SelectedTowers[towerName] then
		InfoFrame.Equip.Text = "Unequip"
	else
		InfoFrame.Equip.Text = "Equip"
	end

	InfoFrame.TowerName.Text = towerName
	InfoFrame.TowerRarity.Text = towerRarity
	InfoFrame.TowerLevel.Text = "Level " .. towerInstance.Level

	InfoFrame.TowerName.TextColor3 = towerGenerator.GenerateColor(towerRarity)
	InfoFrame.TowerRarity.TextColor3 = towerGenerator.GenerateColor(towerRarity)
	InfoFrame.Duplicates.Text = "Duplicates: " .. towerInstance.Duplicates
	
	InfoFrame.Upgrade.Text = "Upgrade (" .. (towerInstance.Level * 50) .. " Orbs)"
		
	local viewPort = InfoFrame.ViewportCharacter:Clone()
	viewPort.Parent = InfoFrame
	viewPort.Name = towerName
	viewPort.Visible = true

	local towerModel = ReplicatedStorage.Towers:FindFirstChild(towerName)

	local TowerTemplate = towerModel:Clone()
	TowerTemplate.Parent = viewPort
	local Camera = Instance.new("Camera")
	Camera.Parent = viewPort
	viewPort.CurrentCamera = Camera

	Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

	Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)
	
	playAnimation(TowerTemplate, "Idle")
	
	InfoFrame.Upgrade.Activated:Connect(function()
		if not debounce then
			debounce = true 
			
			if not table.find(towersSelected, towerInstance.UUID) then
				local amountOfOrbs = 50 * towerInstance.Level 

				if playerData.Orbs >= amountOfOrbs then
					ReplicatedStorage.Events.UpgradeUnit:FireServer(towerInstance, amountOfOrbs)
					print("Sent")
				else
					gui.MessageFrame.MessageText.Text = "You need " .. amountOfOrbs .. " orbs to upgrade this tower"
					gui.MessageFrame.MessageText.TextColor3 = Color3.fromRGB(255,0,0)
					gui.MessageFrame.MessageText.Visible = true
					wait(1)
					gui.MessageFrame.MessageText.Visible = false
				end

				ReplicatedStorage.Events.FinishedUpgrading.OnClientEvent:Connect(function()
					updateItems()
				end)
			else
				gui.MessageFrame.MessageText.Text = "Unequip your tower first"
				gui.MessageFrame.MessageText.TextColor3 = Color3.fromRGB(255,0,0)
				gui.MessageFrame.MessageText.Visible = true
				wait(1)
				gui.MessageFrame.MessageText.Visible = false
			end
			
			wait(1)
			
			debounce = false
		end
	end)
	
	InfoFrame.Equip.Activated:Connect(function()
		if not debounce then
			debounce = true
			interactItem(towerInstance)
			if playerData.SelectedTowers[towerName] then
				InfoFrame.Equip.Text = "Unequip"
			else
				InfoFrame.Equip.Text = "Equip"
			end		
			wait(1)
			debounce = false
		end
	end)
end

function updateItems()
	info.Visible = false
	playerData = getDataFunc:InvokeServer()
	local towersSelected = {}
	for i, tower in pairs(playerData.SelectedTowers) do
		table.insert(towersSelected, tower.UUID)
	end
	
	local amountOfTowers = 0
	
	for i, tower in pairs(playerData.OwnedTowers) do
		amountOfTowers += 1
	end

	for i, tower in pairs(playerData.OwnedTowers) do
	
		local oldButton = itemsFrame:FindFirstChild(tower.UUID)
		if oldButton then
			oldButton:Destroy()
		end
		
			local newButton = template:Clone()
			newButton.Name = tower.UUID
			newButton.Parent = gui.Container.ScrollingFrame
			newButton.Visible = true
		newButton.TowerName.Text = tower.Name
		newButton.Level.Text = "Level " .. tower.Level
			newButton.TowerName.TextColor3 = towerGenerator.GenerateColor(tower.Rarity)
		newButton.BackgroundColor3 = towerGenerator.GenerateColor(tower.Rarity)
		local Rarity = Instance.new("StringValue")
		Rarity.Parent = newButton
		Rarity.Value = tower.Rarity
		Rarity.Name = "Rarity"
		local UUID = Instance.new("StringValue")
		UUID.Parent = newButton
		UUID.Value = tower.UUID
		UUID.Name = "UUID"
		local TowerNameValue = Instance.new("StringValue")
		TowerNameValue.Parent = newButton
		TowerNameValue.Value = tower.Name
		TowerNameValue.Name = "TowerNameValue"
		if tower.Rarity == "Immortal" then
			newButton.ImmortalFrame.Visible = true
		end
		if table.find(towersSelected, tower.UUID) then
			newButton.Equipped.Visible = true
		else
			newButton.Equipped.Visible = false
		end

		if tower.Rarity == "Common" and not table.find(towersSelected, tower.UUID) then
			newButton.LayoutOrder = 10
		elseif tower.Rarity == "Rare" and not table.find(towersSelected, tower.UUID) then
			newButton.LayoutOrder = 9
		elseif tower.Rarity == "Epic" and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 8
		elseif tower.Rarity == "Legendary"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 7
		elseif tower.Rarity == "Mythic"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 6
		elseif tower.Rarity == "Godly"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 5
		elseif tower.Rarity == "Celestial"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 4
		elseif tower.Rarity == "Divine"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 3
		elseif tower.Rarity == "Immortal"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 2
		elseif tower.Rarity == "Secret"  and not table.find(towersSelected, tower.UUID)then
			newButton.LayoutOrder = 1
		elseif table.find(towersSelected, tower.UUID) then
			newButton.LayoutOrder = 0
		end
				
			local towerModel = ReplicatedStorage.Towers:FindFirstChild(tower.Name)
			
			local TowerTemplate = towerModel:Clone()
			TowerTemplate.Parent = newButton.ViewportCharacter.WorldModel
			local Camera = Instance.new("Camera")
			Camera.Parent = newButton.ViewportCharacter
			newButton.ViewportCharacter.CurrentCamera = Camera

			Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)

		Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)
		
		playAnimation(TowerTemplate, "Idle")
			
		newButton.Activated:Connect(function()
			SelectTower(tower,tower.UUID, tower.Name, tower.Rarity)
			info.Visible = true
		end)
	end
end

local function toggleShop()
	updateItems()		
	
	gui.Container.Visible = not gui.Container.Visible
	if gui.Shop.Visible then
		gui.Shop.Visible = false
	end
	if gui.Materials.Visible then
		gui.Materials.Visible = false
	end
	if gui.Container.Visible then
		playerData = getDataFunc:InvokeServer()
		updateItems()		
	end
end

local function setupShop()
	script.Parent.Side.Inventory.Activated:Connect(toggleShop)
	
	exit.Activated:Connect(toggleShop)
end

searchBar.Changed:Connect(updateResults)

setupShop()
