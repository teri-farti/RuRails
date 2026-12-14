Tools = {"Broken bottle"}
local ServerTools = game:GetService("DataStoreService"):GetDataStore("PlayerTool")


function Forech(T, P)
	for _, child in ipairs(T:GetChildren()) do 
		if child.ClassName == "BasePart" or child.ClassName == "Part" or child.ClassName == "UnionOperation"  or child.ClassName == "MeshPart" or child.ClassName == "WedgePart" or child.ClassName == "CornerWedgePart" or child.ClassName == "SpherePart" or child.ClassName == "CylinderPart" then 
			child.CanCollide = false
			local wel = Instance.new("Weld")
			wel.Parent = child
			wel.Part0 = child
			wel.Part1 = P
		elseif child.ClassName == "Model" then
			Forech(child)
		end 
	end
end


game.Players.PlayerAdded:Connect(function(player)
	if ServerTools:GetAsync(player.UserId) == nil then
		ServerTools:SetAsync(player.UserId, {})
	end
	player.CharacterAdded:Connect(function(char)
		--if player.Name == "TerI_FARTl" then
			--player.Character.Humanoid.MaxHealth = 10000
			--player.Character.Humanoid.Health = 10000
			--player.CameraMaxZoomDistance = 111
		--end
		for i,v in ipairs(Tools) do 
			game.ReplicatedStorage.Tools[v]:Clone().Parent = player.Backpack
		end

		for i,v in ipairs(ServerTools:GetAsync(player.UserId)) do 
			game.ReplicatedStorage.Tools[v]:Clone().Parent = player.Backpack
			local t = ServerTools:GetAsync(player.UserId)
			t[#t] = nil 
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