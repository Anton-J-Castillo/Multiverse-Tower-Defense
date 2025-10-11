local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Handler = ReplicatedStorage.Handler

Handler.OnServerEvent:Connect(function(Player, PlayerName, Amount)
	if not Player then return end
	if not PlayerName then return end
	if not Amount then return end
	if Player and PlayerName and tonumber(Amount) then
		if Player.leaderstats.Gold.Value >= tonumber(Amount) then
			if Players:FindFirstChild(PlayerName) then
				local Other = Players:FindFirstChild(PlayerName)
				Player.leaderstats.Gold.Value -= tonumber(Amount)
				Other.leaderstats.Gold.Value += tonumber(Amount)
			else
				return
			end
		else
			return
		end
	end
end)