--local Player = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
local ServerTools = game:GetService("DataStoreService"):GetDataStore("PlayerTool")
local gold = game:GetService("DataStoreService"):GetDataStore("PlayerGold")
local ToolName = script.Parent.Parent.Parent.Name
script.Parent.ObjectText = ToolName .. " $" .. script.Parent.Parent.Parent.Cash.Value
script.Parent.Triggered:Connect(function(plr)
	if plr.leaderstats.Cash.Value >= script.Parent.Parent.Parent.Cash.Value then
		plr.leaderstats.Cash.Value -= script.Parent.Parent.Parent.Cash.Value
		local t = gold:GetAsync(plr.UserId)
		t -= script.Parent.Parent.Parent.Cash.Value
		gold:SetAsync(plr.UserId, t)
		script.Parent.Parent.Click:Play()
		local tool = game.ReplicatedStorage.Tools[ToolName]:clone()
		tool.Parent = plr.Backpack
		local t = ServerTools:GetAsync(plr.UserId)
		t[#t+1] = ToolName
		ServerTools:SetAsync(plr.UserId, t)
	end
end)