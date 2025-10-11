local Player = game.Players.LocalPlayer
local LoadMap = game.ReplicatedStorage.Events:WaitForChild("LoadMap")
local GetData = game.ReplicatedStorage.Functions.GetData

local playerData = {}

for i, player in pairs(game.Players:GetPlayers()) do
	repeat playerData = GetData:InvokeServer(player)

	until playerData ~= nil
	print(playerData)
	
	if playerData.LobbyOwner == true then
		if not workspace.Info.Started.Value then
			LoadMap:FireServer()
			workspace.Info.Started.Value = true
		end
	end
end
