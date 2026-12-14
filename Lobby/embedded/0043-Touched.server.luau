--local Player = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
local ServerTools = game:GetService("DataStoreService"):GetDataStore("PlayerTool")
local ToolName = script.Parent.Parent.Parent.Name
script.Parent.ObjectText = ToolName .. " $" .. script.Parent.Parent.Parent.Cash.Value
script.Parent.Triggered:Connect(function(plr)
	if plr.leaderstats.Cash.Value >= script.Parent.Parent.Parent.Cash.Value then
		plr.leaderstats.Cash.Value -= script.Parent.Parent.Parent.Cash.Value
		script.Parent.Parent.Click:Play()
		tool = game.ReplicatedStorage.Tools[ToolName]:clone()
		tool.Parent = plr.Backpack
		ServerTools:SetAsync(plr.UserId, ToolName)
	end
end)