local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local cameraShaker = require(ReplicatedStorage.EffectModules:WaitForChild("CameraShaker"))
local rock = require(ReplicatedStorage.EffectModules:WaitForChild("RockScript"))

local AbilityVFXEvent = ReplicatedStorage.Events:WaitForChild("AbilityVFX")
local abilityFolder = ReplicatedStorage.Abilities

local events = ReplicatedStorage:WaitForChild("Events")
local animateTowerEvent = events:WaitForChild("AnimateTower")
local chargetowerevent = events:WaitForChild("chargetower")
local endtowerevent = events:WaitForChild("endtower")
local replicateEffects = events:WaitForChild("ReplicateEffects")

local function setAnimation(object, animName)
	local humanoid = object:WaitForChild("Humanoid")
	if not humanoid then return end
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

local function GenerateEffect(tower, target)
	
	while target:FindFirstChild("Humanoid") and target:FindFirstChild("HumanoidRootPart") do
		if target:FindFirstChild("Humanoid") and target:FindFirstChild("HumanoidRootPart") then
			if tower.Config.Ability.Value == "Ionic Discharge" and target:FindFirstChild("HumanoidRootPart") then
				
				local AbilityPart = abilityFolder.Discharge
				local Discharge = AbilityPart:Clone()
				Discharge.CFrame = tower.LowerTorso.CFrame
				Discharge.Parent = workspace.AbilityParts
				
				Debris:AddItem(Discharge, 5)
				
				local sizeChangeSpeed = Vector3.new(10,10,10) 
				local sizeChangeDuration = 3

				local startTime = tick() 

				while tick() - startTime < sizeChangeDuration do
					local deltaTime = wait(1 / 60)

					Discharge.Size = Discharge.Size + sizeChangeSpeed * deltaTime
				end
				
				Discharge.Transparency = 1
				
				Discharge.Lightning.Enabled = true
				
				break
				
			end
			
		else
			break
		end
	end	
end

AbilityVFXEvent.OnClientEvent:Connect(function(tower, target)
	if tower.Config:FindFirstChild("Ability") then
		GenerateEffect(tower, target)
	end
end)
