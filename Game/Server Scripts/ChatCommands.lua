local mob = require(game.ServerScriptService.Main:WaitForChild("Mob"))

local Admins = {
	[2005409372] = true
}

game.Players.PlayerAdded:Connect(function(plr)
	if Admins[plr.UserId] then
		plr.Chatted:Connect(function(msg)
			msg = string.lower(msg)
			
			if msg == "!enemy titan red mech" then
				mob.Spawn("Titan Red Mech", 1, workspace.Map:FindFirstChildOfClass("Folder"))
			end
			
		end)
	end
end)