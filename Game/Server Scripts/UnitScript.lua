local ReplicatedStorage = game:GetService("ReplicatedStorage")
local event = ReplicatedStorage:WaitForChild("Events")
local unitE = event:WaitForChild("Unit")

unitE.Event:Connect(function(name, amount, tower)
	local unit = require(game.ServerScriptService.Main.Unit)
	unit.Spawn(name, amount, tower)
end)