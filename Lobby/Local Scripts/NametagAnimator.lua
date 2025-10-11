local RunService=game:GetService('RunService')
local Players=game:GetService('Players')
local function UpdateTag(Tag,Magnitude)
	local Info=TweenInfo.new(0.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,0)
	if Magnitude<30 then
		if Tag.TweenType.Value~="Up" then
			Tag.TweenType.Value="Up"
			game.TweenService:Create(Tag,Info,{Size=UDim2.new(8,0,2,0)}):Play()
		end
	else if Tag.TweenType.Value~="Down" then
			Tag.TweenType.Value="Down"
			game.TweenService:Create(Tag,Info,{Size=UDim2.new(0,0,0,0)}):Play()
		end
	end
end
RunService.RenderStepped:Connect(function()
	if not Players.LocalPlayer.Character then return end
	if not Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
	for a, b in pairs(Players:GetPlayers()) do 
		if b~=Players.LocalPlayer then
			if b.Character and b.Character:FindFirstChild("Nametag") and b.Character:FindFirstChild("HumanoidRootPart") then
				UpdateTag(b.Character.Nametag,(b.Character:FindFirstChild("HumanoidRootPart").Position-Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
			end
		end
	end
end)