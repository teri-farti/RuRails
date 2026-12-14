Tools = {"Broken bottle"}
local ServerTools = game:GetService("DataStoreService"):GetDataStore("PlayerTool")

game.Players.PlayerAdded:Connect(function(player)
	if ServerTools:GetAsync(player.UserId) == nil then
		ServerTools:SetAsync(player.UserId, {})
	end
	player.CharacterAdded:Connect(function(char)
		for i,v in ipairs(Tools) do 
			game.ReplicatedStorage.Tools[v]:Clone().Parent = player.Backpack
		end
		
		for i,v in ipairs(ServerTools:GetAsync(player.UserId)) do 
			game.ReplicatedStorage.Tools[v]:Clone().Parent = player.Backpack
			local t = ServerTools:GetAsync(player.UserId)
			ServerTools:SetAsync(player.UserId, t)
		end
		if game.MarketplaceService:UserOwnsGamePassAsync(player.UserId, 1118156912) then
			game.ReplicatedStorage.Tools["Gold Knife"]:Clone().Parent = player.Backpack
		end
		if game.MarketplaceService:UserOwnsGamePassAsync(player.UserId, 1117977390) then
			game.ReplicatedStorage.Tools["Gold Shotgun"]:Clone().Parent = player.Backpack
		end
	end)
	player.CharacterAdded:Connect(function()
		player.CameraMode = "Classic"
	end)
end)