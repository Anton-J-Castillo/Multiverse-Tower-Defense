local NametagSettings={
	['ShowsDisplayName']=false;
	['DisplayPremium']=true;
	['DisplayOwner']=true;
	['DisplayAdmins']={
		true;
		AdminList={"ZeraoraGamingYT","AnotherUsername"}
	};
}
--[[]]--
local PlayersService=game:GetService('Players')
PlayersService.PlayerAdded:Connect(function(Player)	
	local function LoadOverhead(Character)
		repeat wait() until not Character or Character:FindFirstChild("Head")
		Character:WaitForChild("Humanoid")
		local Tag=script['Nametag']:Clone()
		local Text=Player.Name
		if NametagSettings.ShowsDisplayName then
			Text=Player.DisplayName
		end
		Tag.PlayerName.Text= Text
		if NametagSettings.DisplayPremium and Player.MembershipType==Enum.MembershipType.Premium then
			Tag.Icons.Premium.Visible=true
		end
		if NametagSettings.DisplayOwner then
			local success, result = pcall(function()
				return game.CreatorType == Enum.CreatorType.Group and Player:GetRankInGroup(game.CreatorId) == 255 or game.CreatorId == Player.UserId
			end)
			if success and result then
				Tag.Icons.Owner.Visible=true
			end
		end
		if NametagSettings.DisplayAdmins[1] then
			local result
			for a, b in pairs(NametagSettings.DisplayAdmins.AdminList) do 
				if Player.Name==b or Player.DisplayName==b then
					result=true
					break
				end
			end
			if result then
				Tag.Icons.Admin.Visible=true
			end
		end
		--[[
		local Params=RaycastParams.new()
		Params.FilterType=Enum.RaycastFilterType.Include
		Params.FilterDescendantsInstances={Character}
		local Raycast=workspace:Raycast(Character:FindFirstChild("Head").Position+Vector3.new(0,5,0),Vector3.new(0,-100,0),Params);
		if Raycast then
			local Position=Raycast.Position
			local Difference=(Position.Y-Character.HumanoidRootPart.Position.Y)
			Tag.StudsOffset=Vector3.new(0,Difference,0)
		else Tag.StudsOffset=Vector3.new(0,Character.Humanoid.HipHeight+0.1,0)
		end
		--]]
		Tag.StudsOffset=Vector3.new(0,(Character.Head.Position.Y-Character.HumanoidRootPart.Position.Y)+1.5,0)
		Character.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
		Tag.Parent=Character
		Tag.Adornee=Character:FindFirstChild("Head")
	end
	Player.CharacterAdded:Connect(function(Character)
		LoadOverhead(Character)
	end)
end)