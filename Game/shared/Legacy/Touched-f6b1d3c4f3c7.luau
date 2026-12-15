--local Player = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
local ToolName = script.Parent.Parent.Parent.Name
script.Parent.ObjectText = ToolName .. " $" .. script.Parent.Parent.Parent.Cash.Value
script.Parent.Triggered:Connect(function(plr)
	if plr.leaderstats.Cash.Value >= script.Parent.Parent.Parent.Cash.Value then
		plr.leaderstats.Cash.Value -= script.Parent.Parent.Parent.Cash.Value
		script.Parent.Parent.Click:Play()
		plr.Arm.minigun.Value += 100
	end
end)