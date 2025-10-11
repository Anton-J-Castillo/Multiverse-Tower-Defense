local players = game:GetService("Players")
local marketplaceService = game:GetService("MarketplaceService")

local gamepassID = 206794024

players.PlayerAdded:Connect(function(player)
	local gamepassValue = Instance.new("IntValue")
	gamepassValue.Name = "2xCoins"
	gamepassValue.Value = 1
	gamepassValue.Parent = player
	
	if marketplaceService:UserOwnsGamePassAsync(player.UserId, gamepassID) then
		gamepassValue.Value = 2
	end
end)