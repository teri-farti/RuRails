local ServerTools = game:GetService("DataStoreService"):GetDataStore("PlayerGold")
game.Players.PlayerAdded:Connect(function(plr)
	game.MarketplaceService.ProcessReceipt = function(receiptInfo)
		local plrPurchased = game.Players:GetPlayerByUserId(receiptInfo.PlayerId)
		if plrPurchased == plr then
			if not plrPurchased then
				return Enum.ProductPurchaseDecision.NotProcessedYet
			elseif receiptInfo.ProductId == 3247295706 then
				ServerTools:SetAsync(plr.UserId, ServerTools:GetAsync(plr.UserId)+100)
				plr.leaderstats.Cash.Value += 100
				return Enum.ProductPurchaseDecision.PurchaseGranted
			elseif receiptInfo.ProductId == 3247295827 then
				ServerTools:SetAsync(plr.UserId, ServerTools:GetAsync(plr.UserId)+250)
				plr.leaderstats.Cash.Value += 250
				return Enum.ProductPurchaseDecision.PurchaseGranted
			elseif receiptInfo.ProductId == 3247296015 then
				ServerTools:SetAsync(plr.UserId, ServerTools:GetAsync(plr.UserId)+500)
				plr.leaderstats.Cash.Value += 500
			elseif receiptInfo.ProductId == 1118156912 then
				game.ReplicatedStorage.Tools["Gold Knife"]:Clone().Parent = plr.Backpack
				return Enum.ProductPurchaseDecision.PurchaseGranted
			elseif receiptInfo.ProductId == 1117977390 then
				game.ReplicatedStorage.Tools["Gold Shotgun"]:Clone().Parent = plr.Backpack
				return Enum.ProductPurchaseDecision.PurchaseGranted
			end
		end
	end
end)