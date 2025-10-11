local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local wave = workspace.Info.Wave
local info = workspace.Info

local minutes = info.Minutes
local seconds = info.Seconds
local timeValue = info.Time

wave.Changed:Connect(function(change)
		minutes.Value = math.random(0, 0)
		--if wave.Value == 24 or wave.Value == 31 then
		--	minutes.Value = 100
		--end
		seconds.Value = math.random(45, 55)
		repeat wait(1)
			seconds.Value -= 1
			if seconds.Value < 0 then
				minutes.Value -= 1
				seconds.Value = 60
			end
			if minutes.Value < 10 and seconds.Value < 10 then
				timeValue.Value = "0" .. minutes.Value .. ":0" .. seconds.Value
			else
				timeValue.Value = minutes.Value .. ":" .. seconds.Value
			end

		until minutes.Value <= 0 and seconds.Value <= 0 or #workspace.Mobs:GetChildren() <= 0
end)