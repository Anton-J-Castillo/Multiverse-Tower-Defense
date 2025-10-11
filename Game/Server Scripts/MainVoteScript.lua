local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local skip = ReplicatedStorage:WaitForChild("Skip")
local info = workspace:WaitForChild("Info")

local events = ReplicatedStorage:WaitForChild("Events")
local SkipVoteEvent = events:WaitForChild("SkipVoteEvent")
local showSkip = events:WaitForChild("ShowSkipEvent")

info.Seconds.Changed:Connect(function(changed)
	if changed == 40 and info.Minutes.Value == 0 and info.Wave.Value < 25 then
		showSkip:FireAllClients(true)
	elseif changed == 1 and info.Minutes.Value == 0 or #workspace.Mobs:GetChildren() <= 0 and info.Wave.Value < 25 then
		showSkip:FireAllClients(false)
	end
end)

SkipVoteEvent.OnServerEvent:Connect(function(player, button)	
	if button == "Skip" then
		if skip.Pass.Value >= 1 then
			skip.Pass.Value -= 1
		end
		skip.Skip.Value += 1
		
	elseif button == "Pass" then
		if skip.Skip.Value >= 1 then
			skip.Skip.Value -= 1
		end
		skip.Pass.Value += 1
	end
	
	if skip.Skip.Value >= #Players:GetChildren() then
		info.Seconds.Value = 1
		info.Minutes.Value = 0
		
		skip.Skip.Value = 0 
		skip.Pass.Value = 0
		
	elseif skip.Pass.Value >= #Players:GetChildren() then
		showSkip:FireAllClients(false)
		skip.Skip.Value = 0
		skip.Pass.Value = 0
	end
end)