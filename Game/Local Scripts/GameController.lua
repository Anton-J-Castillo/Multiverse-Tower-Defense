repeat wait(0.1)
	
until game.Players.LocalPlayer.CharacterAppearanceLoaded

local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local modules = ReplicatedStorage:WaitForChild("Modules")
local health = require(modules:WaitForChild("Health"))
local abilityConfig = require(ReplicatedStorage.Configs:WaitForChild("Abilities"))

local gold = Players.LocalPlayer.leaderstats:WaitForChild("Gold")
local towers = ReplicatedStorage:WaitForChild("Towers")

local functions = ReplicatedStorage:WaitForChild("Functions")
local requestTowerFunction = functions:WaitForChild("RequestTower")
local spawnTowerFunction = functions:WaitForChild("SpawnTower")
local sellTowerFunction = functions:WaitForChild("SellTower")
local changeModeFunction = functions:WaitForChild("ChangeTowerMode")
local getDataFunction = functions:WaitForChild("GetData")
local donateEvent = ReplicatedStorage:WaitForChild("Handler")

local camera = workspace.CurrentCamera
local gui = script.Parent
local AllGui = script.Parent.Parent
local info = workspace:WaitForChild("Info")

local hoveredInstance = nil
local selectedTower = nil
local towerToSpawn = nil
local canPlace = false
local rotation = 0
local placedTowers = 0
local maxTowers = 20
local lastTouch = tick()

local debounce = false
local buttonDebounce = false
local savedPosition =nil

local function updateAngleLines(tower, angleLine1, angleLine2)
	if not tower then return end
	local config = tower:FindFirstChild("Config") -- It was erroring so had to add thing above and FindFirstChild("thing"),\n (fr)
	if not config then return end
	local angle = config:FindFirstChild("Angle") -- Instead of just config.thing
	local AOE = config:FindFirstChild("AOE")
	local range = config:FindFirstChild("Range")
	
	if not range then return end
	if not AOE then return end
	if not angle then return end
	if config.Angle.Value == 360 then return end

	local angleThreshold = math.rad(angle.Value)
	local VisualangleThreshold = math.rad(angle.Value*2-10)
	local frontLineLength = range.Value
	local direction = tower.HumanoidRootPart.CFrame.lookVector
	local halfAngle = VisualangleThreshold / 2

	-- Calculating the position of the lines
	local height = (tower.PrimaryPart.Size.Y) - (tower.Humanoid.HipHeight / 2)
	local topPosition = tower.HumanoidRootPart.Position
	local offset1 = CFrame.Angles(0, halfAngle, 0) * direction * (frontLineLength / 2)
	local offset2 = CFrame.Angles(0, -halfAngle, 0) * direction * (frontLineLength / 2)

	local topPositionOffset = Vector3.new(tower.PrimaryPart.CFrame.X, height, tower.PrimaryPart.CFrame.Z)

	-- Update the positions of the lines
	angleLine1.Position = topPositionOffset
	angleLine1.CFrame = CFrame.new(topPositionOffset + offset1, topPositionOffset - offset1)
	angleLine2.Position = topPositionOffset
	angleLine2.CFrame = CFrame.new(topPositionOffset + offset2, topPositionOffset - offset2)
	--BIG TOWER = BAD, it will be X shape, atleast if too big, if your towers are, test and calculate how it should be yourself since im lazy to find out how to make it normally
end

local function createAngleLines(tower, placeholder)
	if not tower then return end

	local config = tower.Config
	local range = config.Range
	local AOE = config.AOE
	if not AOE then return end
	if not range then return end
	if config.Angle.Value == 360 then return end

	local frontLineLength = range.Value - 6.5
	--Customize part properties as u want
	local line1 = Instance.new("Part")
	line1.Material = Enum.Material.Neon
	line1.Name = "AngleLine1"
	line1.Anchored = true
	line1.CanCollide = false
	line1.Transparency = 0
	line1.Color = Color3.fromRGB(0, 0, 0)
	line1.Size = Vector3.new(0.3, 0.3, frontLineLength) -- Adjust size as needed, X (aka first number) is horizontally (i forgor word) length.... Second number is Y, represents height of part, u can change them and see what will change
	if placeholder then
		line1.Parent = tower
	else
		line1.Parent = workspace.Camera
	end

	local line2 = line1:Clone()
	line2.Name = "AngleLine2"
	line2.Parent = line1.Parent

	local highlighter = Instance.new("Highlight") -- Highlight cuz yes, it's cool
	highlighter.OutlineColor = Color3.new(0, 0, 0)
	highlighter.FillColor = Color3.new(1, 1, 1)
	highlighter.FillTransparency = 0
	highlighter.OutlineTransparency = 0.1
	highlighter.DepthMode = Enum.HighlightDepthMode.Occluded
	highlighter.Parent = line1

	local highlighter2 = highlighter:Clone()
	highlighter2.Parent = line2

	return line1, line2
end

local function createCircle(tower, placeholder)	
	local config = tower.Config
	local range = config.Range
	local AOE = config.SplashArea
	
	local range = tower.Config.Range.Value
	local height = (tower.PrimaryPart.Size.Y / 2) + tower.Humanoid.HipHeight
	local offset = CFrame.new(0, -height, 0)
	
	if placeholder == true then
		local p = Instance.new("Part")
		p.Name = "Circle"
		p.Shape = Enum.PartType.Cylinder
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(77, 77, 77)
		p.Transparency = 0.3
		
		p.Size = Vector3.new(.4, config.SplashArea.Value, config.SplashArea.Value)
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = false
		p.CastShadow = false
		p.Position = tower.HumanoidRootPart.Position + tower.HumanoidRootPart.CFrame.LookVector * 20
		p.Orientation = Vector3.new(0, 0, 90)
		p.Anchored = true 
		p.Parent = workspace.Camera
		
		return p
	end
end

local function updateCircle(tower, circle, target)
	if not tower then return end

	if circle and not target  then
		circle.Position = tower.HumanoidRootPart.Position + tower.HumanoidRootPart.CFrame.LookVector * 20
	else
		circle.Position = target.HumanoidRootPart.Position
		savedPosition = circle.Position
	end
end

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
	if animName == "Idle" then
		animationTrack:AdjustSpeed(0.5)
	end

	if animationTrack then
		animationTrack:Play()
	else
		warn("Animation track does not exist")
		return
	end
end

local function MouseRaycast(model)
	local mousePosition = UserInputService:GetMouseLocation()
	local mouseRay = camera:ViewportPointToRay(mousePosition.X, mousePosition.Y)
	local raycastParams = RaycastParams.new()
	
	local blacklist = camera:GetChildren()
	table.insert(blacklist, model)
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = blacklist

	local raycastResult = workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 1000, raycastParams)
	
	return raycastResult
end

local function CreateRangeCircle(tower, placeholder)

	local range = tower.Config.Range.Value
	local height = (tower.PrimaryPart.Size.Y / 2) + tower.Humanoid.HipHeight
	local offset = CFrame.new(0, -height, 0)

	local p = Instance.new("Part")
	p.Name = "Range"
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(0,70, 255)
	p.Transparency = 0.7
	p.Color = Color3.new(0, .8, 1)
	p.Size = Vector3.new(0, 0, 0)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = tower.PrimaryPart.CFrame * offset * CFrame.Angles(0, 0, math.rad(90))
	p.CanCollide = false
	p.CastShadow = false
	p.Anchored = true
	p.Parent = workspace.Camera
	local h = Instance.new("Highlight")
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.FillTransparency = 1
	h.OutlineColor = Color3.new(1, 1, 1)
	h.OutlineTransparency = 0
	h.Parent = p

	if placeholder then
		p.Anchored = false
		if tower.Config.Size then
			local size = tower.Config.Size.Value
			if size == "Normal" then
				p.Size = Vector3.new(.3, range * 2.25, range * 2.25)
			elseif size == "Small" then
				p.Size = Vector3.new(.6, range * 3, range * 3)
			end
		end
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = p
		weld.Part1 = tower.PrimaryPart
		weld.Parent = p
		p.Parent = tower
	else
		p.Anchored = true
		p.Parent = workspace.Camera
	end

end

local function TweenRangeCircle(tower, placeholder)
	local range = tower.Config.Range.Value 
	local cameraRangeCircle = workspace.Camera:FindFirstChild("Range")
	local towerRangeCircle = tower:FindFirstChild("Range")

	if cameraRangeCircle then
		cameraRangeCircle.Anchored = true
		local rangeTween = TweenService:Create(cameraRangeCircle, TweenInfo.new(.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0), {Size = Vector3.new(.3, range * 1.8, range * 1.8)})
		rangeTween:Play()
	end
	if placeholder then
		towerRangeCircle.Anchored = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = towerRangeCircle
		weld.Part1 = tower.PrimaryPart
		weld.Parent = towerRangeCircle
		local rangeTween = TweenService:Create(towerRangeCircle, TweenInfo.new(.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0), {Size = Vector3.new(.3, range *1.8, range *1.8)})
		rangeTween:Play()
	end

end

local function RemovePlaceholderTower()
	if towerToSpawn then
		towerToSpawn:Destroy()
		towerToSpawn = nil
		rotation = 0
		gui.BottomFrame.Visible = true
		gui.Controls.Visible = false
		
		for i, BoundaryTower in pairs(workspace.Towers:GetChildren()) do
			for i, Part in pairs(BoundaryTower:GetChildren()) do
				if Part.Name == "Boundary" then
					Part.Transparency = 1
				end
			end
		end
		
	end
end

local function AddPlaceholderTower(name)
	
	local towerExists = towers:FindFirstChild(name)
	if towerExists then
		RemovePlaceholderTower()
		towerToSpawn = towerExists:Clone()
		towerToSpawn.Parent = workspace
		
		for i, BoundaryTower in pairs(workspace.Towers:GetChildren()) do
			for i, Part in pairs(BoundaryTower:GetChildren()) do
				if Part.Name == "Boundary" then
					Part.Transparency = 0.5
				end
			end
		end
		
		if towerToSpawn:FindFirstChild("Config") and towerToSpawn.Config:FindFirstChild("AOE") then
			local angleline1, angleline2 = createAngleLines(towerToSpawn, true)
			task.spawn(function()
				local angleheartbeat
				angleheartbeat = RunService.Heartbeat:Connect(function()
					if not towerToSpawn then angleheartbeat:Disconnect() end
					updateAngleLines(towerToSpawn, angleline1, angleline2)
				end)
			end)
		end
		
		if towerToSpawn.Config:FindFirstChild("SplashArea") then
			local circle = createCircle(towerToSpawn, true)
			task.spawn(function()
				local circleHeartBeat
				circleHeartBeat= RunService.Heartbeat:Connect(function()
					if not towerToSpawn then circleHeartBeat:Disconnect() end
						updateCircle(towerToSpawn, circle)
				end)
			end)
		end
		
		CreateRangeCircle(towerToSpawn, true)
		
		for i, object in ipairs(towerToSpawn:GetDescendants()) do
			if object:IsA("BasePart") then
				object.CollisionGroup = "Tower"
				if object.Name ~= "Range" then
					object.Material = Enum.Material.ForceField
					object.Transparency = 0.3
				end
			end
		end
		
		gui.BottomFrame.Visible = false
		gui.Controls.Visible = true
	end
end

local function ColorPlaceholderTower(color)
	for i, object in ipairs(towerToSpawn:GetDescendants()) do
		if object:IsA("BasePart") then
			object.Color = color
		end
	end
end

local function toggleTowerInfo()
	workspace.Camera:ClearAllChildren()

	if selectedTower then
		if not selectedTower.Config:FindFirstChild("UUID") then
			ReplicatedStorage.Events.UpdateTowerID:FireServer(selectedTower)
		end	
		
		CreateRangeCircle(selectedTower)
		TweenRangeCircle(selectedTower)
		gui.Selection.Visible = true
		
		if selectedTower.Config:FindFirstChild("AOE") then -- If you put AOE bool at every tower, then make it be true to towers that are AOE and add "and selectedTower.Config.AOE.Value"
			local angleline1, angleline2 = createAngleLines(selectedTower)
			task.spawn(function()
				local angleheartbeat
				angleheartbeat = RunService.Heartbeat:Connect(function()
					if not (angleline1 or angleline2) or not (workspace.Camera:FindFirstChild("AngleLine1") or workspace.Camera:FindFirstChild("AngleLine2")) then angleheartbeat:Disconnect() end -- Last time I tested the if not (something or something2) was working
					updateAngleLines(selectedTower, angleline1, angleline2)
				end)
			end)
		end
		
		if selectedTower.Config:FindFirstChild("SplashArea") then
			local circle = createCircle(selectedTower, true)
			
			if savedPosition then 
				circle.Position = savedPosition
			end
			ReplicatedStorage.Events.UpdateSplash.OnClientEvent:Connect(function(target)
				updateCircle(selectedTower, circle, target)
			end)
		end
		
		local config = selectedTower.Config

		local nextName = config:FindFirstChild("Upgrade")
		
		if config:FindFirstChild("CliffTower") then
			gui.Selection.InfoAttributes.HitsFlying.Visible = true
			gui.Selection.InfoAttributes.HitsFlying.Text = "Cliff"
		elseif config:FindFirstChild("HybridTower") then
			gui.Selection.InfoAttributes.HitsFlying.Visible = true
			gui.Selection.InfoAttributes.HitsFlying.Text = "Hybrid"
		else
			gui.Selection.InfoAttributes.HitsFlying.Visible = true
			gui.Selection.InfoAttributes.HitsFlying.Text = "Ground"
		end
		
		if config:FindFirstChild("FreezeTime") then
			gui.Selection.LeveledStats.NextFreezeTime.Visible = true
			gui.Selection.Stats.FreezeTime.Visible = true
			gui.Selection.Stats.FreezeTime.Value.Text = math.ceil(config.FreezeTime.Value * 10) / 10
		else
			gui.Selection.Stats.FreezeTime.Visible = false
			gui.Selection.LeveledStats.NextFreezeTime.Visible = false
		end
		
		if config:FindFirstChild("Support") then
			gui.Selection.Stats.Damage.Visible = false
			gui.Selection.Stats.Cooldown.Visible = false
			gui.Selection.LeveledStats.NextDamage.Visible = false
			gui.Selection.LeveledStats.NextCooldown.Visible = false
			
			if config:FindFirstChild("DamageBuff") then
				gui.Selection.Stats.DamageBuffStat.Visible = true
				gui.Selection.Stats.DamageBuffStat.Value.Text = "+" .. math.floor(((config.DamageBuff.Value + 0.005) - 1) * 100) .. "%"
				gui.Selection.LeveledStats.NextDamageBuffStat.Visible = true
			end
			if config:FindFirstChild("RangeBuff") then
				gui.Selection.Stats.RangeBuffStat.Visible = true
				gui.Selection.Stats.RangeBuffStat.Value.Text = "+" .. math.floor(((config.RangeBuff.Value + 0.005) - 1) * 100) ..  "%"
				gui.Selection.LeveledStats.NextRangeBuffStat.Visible = true
			end
			if config:FindFirstChild("CooldownBuff") then
				gui.Selection.Stats.CooldownBuffStat.Visible = true
				gui.Selection.Stats.CooldownBuffStat.Value.Text = "-" .. math.floor((1 - (config.CooldownBuff.Value + 0.005)) *100) ..  "%"
				gui.Selection.LeveledStats.NextCooldownBuffStat.Visible = true
			end
		else
			if not config:FindFirstChild("Farm") then
				gui.Selection.Stats.Damage.Visible = true
				gui.Selection.Stats.Cooldown.Visible = true
				gui.Selection.Stats.DamageBuffStat.Visible = false
				gui.Selection.Stats.RangeBuffStat.Visible = false
				gui.Selection.Stats.CooldownBuffStat.Visible = false
				gui.Selection.LeveledStats.NextDamageBuffStat.Visible = false
				gui.Selection.LeveledStats.NextRangeBuffStat.Visible = false
				gui.Selection.LeveledStats.NextCooldownBuffStat.Visible = false
			end
		end

		if config:FindFirstChild("Farm") then
			gui.Selection.Stats.Money.Visible = true
			gui.Selection.LeveledStats.NextMoney.Visible = true
			gui.Selection.Stats.Damage.Visible = false
			gui.Selection.LeveledStats.NextDamage.Visible = false
			gui.Selection.Stats.Money.Value.Text = math.ceil(config.Cash.Value * 10) / 10
		else
			if not config:FindFirstChild("Support") then
				gui.Selection.Stats.Money.Visible = false
				gui.Selection.Stats.Damage.Visible = true
				gui.Selection.LeveledStats.NextMoney.Visible = false
				gui.Selection.LeveledStats.NextDamage.Visible = true
			end
		end
		
		gui.Selection.Stats.Damage.Value.Text = math.ceil((config.Damage.Value) * 10) / 10
		gui.Selection.Stats.Range.Value.Text = math.ceil(config.Range.Value * 10) / 10
		gui.Selection.Stats.Cooldown.Value.Text = math.ceil(config.Cooldown.Value * 10)/ 10

		if nextName then
			gui.Selection.LeveledStats.NextDamage.Value.Text =  math.floor(config.Damage.Value + 0.005) .. "  >>  " .. math.floor(nextName.Value.Config.Damage.Value + 0.055)
			gui.Selection.LeveledStats.NextCooldown.Value.Text =  math.ceil(config.Cooldown.Value * 10) / 10 .. "  >>  " .. math.ceil(nextName.Value.Config.Cooldown.Value * 10) / 10
			gui.Selection.LeveledStats.NextRange.Value.Text =  math.ceil(config.Range.Value * 10) / 10 .. "  >>  " .. math.ceil(nextName.Value.Config.Range.Value * 10) / 10
			
			if config:FindFirstChild("Support") then
				if config:FindFirstChild("DamageBuff") then
					gui.Selection.LeveledStats.NextDamageBuffStat.Value.Text = math.floor(((config.DamageBuff.Value+0.005) - 1) * 100) .. "%" .. "  >>  " .. math.floor(((nextName.Value.Config.DamageBuff.Value+0.005) - 1) * 100) .. "%"
				end

				if config:FindFirstChild("RangeBuff") then
					gui.Selection.LeveledStats.NextRangeBuffStat.Value.Text = math.floor(((config.RangeBuff.Value +0.005) - 1) * 100) .. "%" .. "  >>  " .. math.floor(((nextName.Value.Config.RangeBuff.Value +0.005) - 1) * 100) .. "%"
				end

				if config:FindFirstChild("CooldownBuff") then
					gui.Selection.LeveledStats.NextCooldownBuffStat.Value.Text = math.floor(((config.CooldownBuff.Value + 0.005) - 1) * 100) .. "%" .. "  >>  " .. math.floor(((nextName.Value.Config.CooldownBuff.Value + 0.005) - 1) * 100) .. "%"
				end

			end
			
			if config:FindFirstChild("FreezeTime") then
				gui.Selection.LeveledStats.NextFreezeTime.Value.Text = math.ceil(config.FreezeTime.Value * 10) / 10 .. "  >>  " .. math.ceil(nextName.Value.Config.FreezeTime.Value * 10) / 10		
			end
			
			if config:FindFirstChild("Farm") then
				gui.Selection.LeveledStats.NextMoney.Value.Text = math.floor(config.Cash.Value + 0.005) .. "  >>  " .. math.floor(nextName.Value.Config.Cash.Value + 0.005)	
			end
		else
			gui.Selection.LeveledStats.NextDamage.Value.Text = "Maxed"
			gui.Selection.LeveledStats.NextRange.Value.Text = "Maxed"
			gui.Selection.LeveledStats.NextCooldown.Value.Text = "Maxed"
			if config:FindFirstChild("FreezeTime") then
				gui.Selection.LeveledStats.NextFreezeTime.Value.Text = "Maxed"
			end
			if config:FindFirstChild("Farm") then
				gui.Selection.LeveledStats.NextMoney.Value.Text = "Maxed"
			end
			if config:FindFirstChild("Support") then
				gui.Selection.LeveledStats.NextRangeBuffStat.Value.Text = "Maxed"
				gui.Selection.LeveledStats.NextDamageBuffStat.Value.Text = "Maxed"
				gui.Selection.LeveledStats.NextCooldownBuffStat.Value.Text = "Maxed"
			end
		end

		gui.Selection.Title.TowerName.Text = selectedTower.Name
		gui.Selection.Title.OwnerName.Text = config.Owner.Value .. "'s"
		gui.Selection.Action.Sell.Title.Text = "Sell" .. " (" .. config.SellValue.Value .. ")"

		local modes = {
			["First"] = "rgb(150, 150, 150)", 
			["Last"] = "rgb(50, 50, 50)",
			["Near"] = "rgb(50, 150, 0)",
			["Strong"] = "rgb(200, 50, 50)",
			["Weak"] = "rgb(50, 100, 200)"
		}
		local color = modes[config.TargetMode.Value]
		gui.Selection.Action.Target.Title.Text = "Target: <font color=\"".. color .. "\">" .. config.TargetMode.Value .. "</font>"
		
		if config:FindFirstChild("Ability") then
			gui.Selection.AbilityButton.Visible = true 
			gui.Selection.AbilityButton.Image = abilityConfig[config.Ability.Value].Image
			if not config.AbilityOnCooldown.Value then
				gui.Selection.AbilityButton.Title.Text = abilityConfig[config.Ability.Value].Name
			else
				gui.Selection.AbilityButton.Title.Text = abilityConfig[config.Ability.Value].Cooldown
			end
			
			gui.Selection.AbilityButton.Activated:Connect(function()
				if not config.AbilityOnCooldown.Value then
					if not buttonDebounce then
						buttonDebounce = true
						
						config.AbilityOnCooldown.Value = true

						ReplicatedStorage.Events.UseAbility:FireServer(selectedTower, config, abilityConfig[config.Ability.Value])
						
						task.spawn(function()
							for i = abilityConfig[config.Ability.Value].Cooldown, 0, -1 do
								wait(1)
								gui.Selection.AbilityButton.Title.Text = i
							end
							config.AbilityOnCooldown.Value = false
						end)

						print("Sent")

						wait(0.5)

						buttonDebounce = false
					end
				end
				
			end)
		elseif not config:FindFirstChild("Ability") then
			gui.Selection.AbilityButton.Visible = false
		end

		if config.Owner.Value == Players.LocalPlayer.Name then
			gui.Selection.Action.Visible = true

			local upgradeTower = config:FindFirstChild("Upgrade")
			if upgradeTower then
				gui.Selection.Action.Upgrade.Visible = true
				gui.Selection.Action.Upgrade.Title.Text = "Upgrade (" .. upgradeTower.Value.Config.Price.Value .. ")"
			else
				gui.Selection.Action.Upgrade.Visible = false
			end
		else
			gui.Selection.Action.Visible = false
		end

	else
		gui.Selection.Visible = false
	end
end

local function SpawnNewTower()
	if canPlace then
		local placedTower = spawnTowerFunction:InvokeServer(towerToSpawn.Name, towerToSpawn.PrimaryPart.CFrame, towerToSpawn.Config.Type.Value)
		if placedTower then
			placedTowers += 1
			selectedTower = placedTower
			RemovePlaceholderTower()
			toggleTowerInfo()
			
			if placedTower.Config.Owner.Value == Players.LocalPlayer.Name then
				local boxHeight = (placedTower.PrimaryPart.Size.Y) - placedTower.Humanoid.HipHeight
				local boxOffset = CFrame.new(0, -boxHeight, 0)
				local boxPrefab = ReplicatedStorage.Abilities:WaitForChild("Box")
				local box = boxPrefab:Clone()
				box.Size = Vector3.new(placedTower.PrimaryPart.Size.Y * 1.75, placedTower.PrimaryPart.Size.Y * 1.75, placedTower.PrimaryPart.Size.Y * 1.75)
				box.Parent = placedTower
				box.CFrame = placedTower.PrimaryPart.CFrame * boxOffset
			end
			
		end			
	end
end

gui.Controls.Cancel.Activated:Connect(RemovePlaceholderTower)

gui.Selection.Action.Target.Activated:Connect(function()
	if selectedTower then
		local modeChangeSuccess = changeModeFunction:InvokeServer(selectedTower)
		if modeChangeSuccess then
			toggleTowerInfo()
		end
	end
end)

gui.Selection.Action.Upgrade.Activated:Connect(function()
	if selectedTower and debounce == false then
		debounce = true
		
		local upgradeTower = selectedTower.Config.Upgrade.Value
		local upgradeSuccess = spawnTowerFunction:InvokeServer(upgradeTower.Name, selectedTower.PrimaryPart.CFrame, selectedTower.Config.Type.Value, selectedTower)
		
		if upgradeSuccess then
			selectedTower = upgradeSuccess
			toggleTowerInfo()
			
			if selectedTower.Config.Owner.Value == Players.LocalPlayer.Name then
				local boxHeight = (selectedTower.PrimaryPart.Size.Y) - selectedTower.Humanoid.HipHeight
				local boxOffset = CFrame.new(0, -boxHeight, 0)
				local boxPrefab = ReplicatedStorage.Abilities:WaitForChild("Box")
				local box = boxPrefab:Clone()
				box.Size = Vector3.new(selectedTower.PrimaryPart.Size.Y * 1.5, selectedTower.PrimaryPart.Size.Y * 1.5, selectedTower.PrimaryPart.Size.Y * 1.5)
				box.Parent = selectedTower
				box.CFrame = selectedTower.PrimaryPart.CFrame * boxOffset
			end
			
			wait(.3)
			
			debounce = false
		end
		
		if debounce == true then
			debounce = false
		end
	end
end)

gui.Selection.Action.Sell.Activated:Connect(function()
	if selectedTower then
		local soldTower = sellTowerFunction:InvokeServer(selectedTower)
		
		if soldTower then
			selectedTower = nil
			placedTowers -= 1
			toggleTowerInfo()
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	
	if towerToSpawn then
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			SpawnNewTower()
		elseif input.UserInputType == Enum.UserInputType.Touch then
			local timeSinceLastTouch = tick() - lastTouch
			if timeSinceLastTouch <= 0.25 then
				SpawnNewTower()
			end
			lastTouch = tick()
		elseif input.KeyCode == Enum.KeyCode.R then
			rotation += 90
		elseif input.KeyCode == Enum.KeyCode.X or input.KeyCode == Enum.KeyCode.C then
			RemovePlaceholderTower()
		end
	elseif hoveredInstance and (input.UserInputType == Enum.UserInputType.MouseButton1 or Enum.UserInputType.Touch) then
		local model = hoveredInstance:FindFirstAncestorOfClass("Model")
		
		if model and model.Parent == workspace.Towers then
			selectedTower = model
		else
			selectedTower = nil
		end
		
		toggleTowerInfo()
	end
end)

RunService.RenderStepped:Connect(function()
	local result = MouseRaycast(towerToSpawn)
	if result and result.Instance then
		if towerToSpawn then
			hoveredInstance = nil
			
			if result.Instance.Parent.Name == "TowerArea" and not towerToSpawn.Config:FindFirstChild("CliffTower") then
				canPlace = true
				ColorPlaceholderTower(Color3.new(0,1,0))
			elseif result.Instance.Parent.Name == "CliffArea" and towerToSpawn.Config:FindFirstChild("CliffTower") then
				canPlace = true
				ColorPlaceholderTower(Color3.new(0,1,0))
			else
				canPlace = false
				ColorPlaceholderTower(Color3.new(1,0,0))
			end
			local x = result.Position.X
			local y = result.Position.Y + towerToSpawn.Humanoid.HipHeight + (towerToSpawn.PrimaryPart.Size.Y / 2)
			local z = result.Position.Z

			local cframe = CFrame.new(x,y,z) * CFrame.Angles(0, math.rad(rotation), 0)
			towerToSpawn:SetPrimaryPartCFrame(cframe)
		else
			hoveredInstance = result.Instance
		end
	else
		hoveredInstance = nil
	end
end)

local function DisplayEndScreen(status)
	local screen = gui.EndScreen

	if status == "GAME OVER" then
		
		screen.Failure:Play()
		screen.Content.Title.TextColor3 = Color3.new(1,0,0)
		screen.ImageColor3 = Color3.new(0, 0, 0)
		screen.Content.Subtitle.Text = "Better luck next time"
		
	elseif status == "VICTORY" then
		
		screen.Victory:Play()
		screen.Content.Title.TextColor3 = Color3.new(0,1,0)
		screen.ImageColor3 = Color3.new(0.6, 1, 0.4)
		screen.Content.Subtitle.Text = "Congratulations you have defeated all the enemies!"
		
	end
	
	local info = workspace.Info
	local coins = math.round(info.Wave.Value * 5)
	local exp = math.round(info.Wave.Value * 2)
	if info.Message.Value == "VICTORY" then
		coins = 500
		exp = 100
	end
	
	screen.Content.Title.Text = status
	screen.Stats.Wave.Text = "Wave: " .. workspace.Info.Wave.Value
	screen.Stats.Coins.Text = "Coins: " .. coins
	screen.Stats.Damage.Text = "Damage: " .. Players.LocalPlayer.leaderstats.Damage.Value
	screen.Stats.Experience.Text = "Experience: " .. exp
	
	screen.Size = UDim2.new(0,0,0,0)
	screen.Visible = true
	
	local tweenStyle = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0)
	local zoomTween = TweenService:Create(screen, tweenStyle, {Size = UDim2.new(1,0,1,0)})
	zoomTween:Play()
	
	local events = ReplicatedStorage:WaitForChild("Events")
	local exitEvent = events:WaitForChild("ExitGame")
	local clicked = nil
	clicked = screen.Exit.Activated:Connect(function()
		clicked:Disconnect()
		screen.Visible = false
		exitEvent:FireServer()
	end)
	
end

local function SetupGameGui()
	if not info.GameRunning.Value then
		return 
	end
	
	gui.Voting.Visible = false
	gui.Info.Health.Visible = true
	gui.Info.Stats.Visible = true
	gui.BottomFrame.Visible = true
	gui.Donate.Visible = true
	
	local map = workspace.Map:FindFirstChildOfClass("Folder")
	if map then
		health.Setup(map:WaitForChild("Base"), gui.Info.Health)
	else
		workspace.Map.ChildAdded:Connect(function(newMap)
			health.Setup(newMap:WaitForChild("Base"), gui.Info.Health)
		end)
	end
	
	workspace.Mobs.ChildAdded:Connect(function(mob)
		health.Setup(mob)
	end)
	workspace.Units.ChildAdded:Connect(function(unit)
		health.Setup(unit)
	end)

	if info.Mode.Value ~= "Infinite" then
		gui.Info.Stats.Wave.Text = "Wave: 0/25" 
		info.Wave.Changed:Connect(function(change)
			gui.Info.Stats.Wave.Text = "Wave: " .. change .. "/" .. "25"
		end)
	else
		gui.Info.Stats.Wave.Text = "Wave: 0" 
		info.Wave.Changed:Connect(function(change)
			gui.Info.Stats.Wave.Text = "Wave: " .. change
		end)
	end

	gold.Changed:Connect(function(change)
		gui.Info.Stats.Gold.Text = "$" .. gold.Value
		script.Parent.BottomFrame.Currency.TextLabel.Text = "$".. gold.Value 

	end)
	gui.Info.Stats.Gold.Text = "$" .. gold.Value

	local playerData = getDataFunction:InvokeServer()
	repeat wait(0.1)
		
	until playerData ~= nil

	script.Parent.BottomFrame.Currency.TextLabel.Text = "$".. gold.Value 
	script.Parent.BottomFrame.Frame.Level.Yellow:TweenSize(UDim2.new(playerData.Experience/ playerData.RequiredExperience, 0, 1, 0))
	script.Parent.BottomFrame.Frame.Level.TextLabel.Text = playerData.Experience .. "/" .. playerData.RequiredExperience
	script.Parent.BottomFrame.Frame.Level.Level.Text = "Level " .. playerData.Level
		
	for i, towerData in pairs(playerData.SelectedTowers) do

		local tower = towers:FindFirstChild(towerData.Name)
		if tower then
			local button = gui.BottomFrame.Frame.Towers.Template:Clone()
			local config = tower:WaitForChild("Config")
			button.Name = tower.Name
			button.Parent = gui.BottomFrame.Frame.Towers
			button.LayoutOrder = config.Price.Value
			button.Price.Text = config.Price.Value
			
			if towerData.Rarity == "Immortal" then
				button.ImmortalFrame.Visible = true
			end
			
			button.Level.Text = "Level " .. towerData.Level
			
			local TowerTemplate = tower:Clone()
			TowerTemplate.Parent = button.ViewportCharacter.WorldModel
			local Camera = Instance.new("Camera")
			Camera.Parent = button.ViewportCharacter
			button.ViewportCharacter.CurrentCamera = Camera
			
			Camera.CFrame = CFrame.new(TowerTemplate.PrimaryPart.Position + TowerTemplate.PrimaryPart.CFrame.LookVector * 1, TowerTemplate.PrimaryPart.Position)
			
			Camera.CFrame = TowerTemplate.PrimaryPart.CFrame * CFrame.Angles(math.rad(15), math.rad(-180), 0) * CFrame.new(0, 0, 5)
			
			playAnimation(TowerTemplate, "Idle")
			
			button.Visible = true

			button.Activated:Connect(function()
				local allowedToSpawn = requestTowerFunction:InvokeServer(tower.Name)
				if allowedToSpawn then
					AddPlaceholderTower(tower.Name)
				end
			end)
		end
	end
end

local function SetupVoteGui()
	if not info.Voting.Value then
		return 
	end
	
	gui.Voting.Visible = true
	
	local events = ReplicatedStorage:WaitForChild("Events")
	local voteEvent = events:WaitForChild("VoteForMode")
	local voteCountUpdate = events:WaitForChild("UpdateVoteCount")
	local modes = require(ReplicatedStorage.Configs:WaitForChild("Modes"))
	
	for i, button in pairs(modes) do
		local newButton = gui.Voting.Modes.Template:Clone()
		newButton.Name = button.Name
		newButton.Title.Text = button.Name
		newButton.Image = button.Image
		newButton.Visible = true
		newButton.Parent = gui.Voting.Modes
		
		if button.Name == "Normal" then
			newButton.LayoutOrder = 1
		elseif button.Name == "Hard" then
			newButton.LayoutOrder = 2
		elseif button.Name == "Nightmare" then
			newButton.LayoutOrder = 3
		elseif button.Name == "Infinite" then
			newButton.LayoutOrder = 4
		end
		
		newButton.Activated:Connect(function()
			voteEvent:FireServer(button.Name)
		end)
	end
	
	voteCountUpdate.OnClientEvent:Connect(function(mapScores)
		for name, voteInfo in pairs(mapScores) do
			local button = gui.Voting.Modes:FindFirstChild(name)
			if button then
				button.Vote.Text = #voteInfo
			end
		end
	end)
	
end

local function LoadGui()	
	gui.Info.Message.Text = info.Message.Value
	
	info.Message.Changed:Connect(function(change)
		gui.Info.Message.Text = change
		if change == "" then
			gui.Info.Message.Visible = false
		else
			gui.Info.Message.Visible = true

			if change == "VICTORY" or change == "GAME OVER" then
				DisplayEndScreen(change)
			end
		end
	end)
	
	gui.Autoskip.Text = "Autoskip: OFF"
	
	game.Players.LocalPlayer:FindFirstChild("GameInfo").AutoSkipping.Changed:Connect(function()
		if game.Players.LocalPlayer:FindFirstChild("GameInfo").AutoSkipping.Value == false then
			gui.Autoskip.Text = "Autoskip: OFF"
		else
			gui.Autoskip.Text = "Autoskip: ON"
		end
	end)
	
	info.Speed.Changed:Connect(function()
		if info.Speed.Value == 2 then
			gui.SpeedUp.Text = "2X Speed"
		else
			gui.SpeedUp.Text = "1X Speed"
		end
	end)
	
	SetupVoteGui()
	SetupGameGui()
	
	info.GameRunning.Changed:Connect(SetupGameGui)
	info.Voting.Changed:Connect(SetupVoteGui)
end

gui.SpeedUp.Activated:Connect(function()
	local playerData = getDataFunction:InvokeServer()
	
		if playerData.LobbyOwner == true and gui.SpeedUp.Text == "1X Speed" then
			ReplicatedStorage.Events.SpeedUp:FireServer("SpeedUp")
		else
			ReplicatedStorage.Events.SpeedUp:FireServer("SlowDown")
		end
end)

gui.Autoskip.Activated:Connect(function()
	if Players.LocalPlayer:FindFirstChild("GameInfo").AutoSkipping.Value == false then
		ReplicatedStorage.Events.ChangeAutoskip:FireServer(true)
	else
		ReplicatedStorage.Events.ChangeAutoskip:FireServer(false)
	end
end)

LoadGui()
