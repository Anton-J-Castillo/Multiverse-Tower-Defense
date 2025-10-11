local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketPlaceService = game:GetService("MarketplaceService")
local BadgeService = game:GetService("BadgeService")
local towers = require(ReplicatedStorage.Configs:WaitForChild("TowerInfo"))
local towerGenerator = require(ReplicatedStorage:WaitForChild("TowerGenerator"))
local towerUtils = require(ReplicatedStorage.TowerModules:WaitForChild("TowerUtils"))
local MaterialConfig = require(ReplicatedStorage.Configs:WaitForChild("Materials"))

local getDataFunc = ReplicatedStorage:WaitForChild("GetData")
local interactItemFunc = ReplicatedStorage:WaitForChild("InteractItem")

local gui = script.Parent
local exit = gui.Materials.Exit
local itemsFrame = gui.Materials.Holder.ScrollingFrame
local info = gui.Materials.Info
local template = gui.Materials.Holder.ScrollingFrame.TemplateButton

local searchBar = gui.Materials.SearchBar

local Badges = game:GetService("BadgeService")
local players = game:GetService("Players")
local player = players.LocalPlayer
local HasBadge = Badges.UserHasBadgeAsync

local debounce = false

local playerData = {}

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

local function SelectTower(Material, MaterialAmount)
	local InfoFrame = gui.Materials.Info
	
	local oldFram = InfoFrame:FindFirstChild(Material.Name)
	if oldFram then
		oldFram:Destroy()
	end
	
	InfoFrame.MaterialName.Text = Material.Name
	InfoFrame.Amount.Text = "Amount: " ..  MaterialAmount
	InfoFrame.ImageLabel.Image = Material.Image
	InfoFrame.Description.Text = Material.Description
end

function updateItems()
	
	playerData = getDataFunc:InvokeServer()

	for i, material in pairs(MaterialConfig) do
	
		local oldButton = itemsFrame:FindFirstChild(material.Name)
		if oldButton then
			oldButton:Destroy()
		end
		
		local newButton = template:Clone()
		newButton.Name = material.Name
		
		newButton.Material.Text = material.Name
		if playerData.Materials[material.Name] then
			newButton.Amount.Text = playerData.Materials[material.Name].Amount
		else
			newButton.Amount.Text = 0
		end
		newButton.ImageLabel.Image = material.Image
		
		newButton.Parent = gui.Materials.Holder.ScrollingFrame
		newButton.Visible = true
		
		newButton.Activated:Connect(function()
			SelectTower(material, if playerData.Materials[material.Name] then playerData.Materials[material.Name].Amount else 0)
		end)
		
	end
end

local function toggleShop()

	gui.Materials.Visible = not gui.Materials.Visible
	if gui.Shop.Visible then
		gui.Shop.Visible = false
	end
	if gui.Container.Visible then
		gui.Container.Visible = false
	end
	if gui.Materials.Visible then
		playerData = getDataFunc:InvokeServer()
		updateItems()
	end
end

local function setupShop()
	script.Parent.Side.Materials.Activated:Connect(toggleShop)
	
	exit.Activated:Connect(toggleShop)
end

searchBar.Changed:Connect(updateResults)

setupShop()
