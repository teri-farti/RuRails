local ServerTools = game:GetService("DataStoreService"):GetDataStore("PlayerGold")
local Wins = game:GetService("DataStoreService"):GetDataStore("PlayerWin")
game.Players.PlayerAdded:Connect(function(player)
	if ServerTools:GetAsync(player.UserId) == nil then
		ServerTools:SetAsync(player.UserId, 0)
	end
	if Wins:GetAsync(player.UserId) == nil then
		Wins:SetAsync(player.UserId, 0)
	end
	local leaderstats= Instance.new("Folder")
	leaderstats.Name= ("leaderstats")
	leaderstats.Parent= player

	local win= Instance.new("IntValue")
	win.Name= ("Wins")
	win.Parent = leaderstats
	win.Value = Wins:GetAsync(player.UserId)

	local cash= Instance.new("IntValue")
	cash.Name= ("Cash")
	cash.Parent = leaderstats
	cash.Value = ServerTools:GetAsync(player.UserId)
	
end)