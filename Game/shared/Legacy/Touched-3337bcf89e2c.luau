--local Player = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
local ToolName = script.Parent.Parent.Parent.Name
script.Parent.ObjectText = ToolName .. " $" .. script.Parent.Parent.Parent.Cash.Value
script.Parent.Triggered:Connect(function(plr)
	if plr.leaderstats.Cash.Value >= script.Parent.Parent.Parent.Cash.Value then
		plr.leaderstats.Cash.Value -= script.Parent.Parent.Parent.Cash.Value
		script.Parent.Parent.Click:Play()
		tool = game.ReplicatedStorage.Models.Tools[ToolName]:clone()
		tool.Parent = workspace
		game:GetService("TweenService"):Create(tool.Handle, TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.Parent.spav.CFrame}):Play()
	end
end)