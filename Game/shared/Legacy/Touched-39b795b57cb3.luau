--local Player = game:GetService("Players"):GetPlayerFromCharacter(hit.Parent)
local ToolName = script.Parent.Parent.Parent.Name
script.Parent.ObjectText = ToolName .. " $" .. script.Parent.Parent.Parent.Cash.Value
script.Parent.Triggered:Connect(function(plr)
	if plr.leaderstats.Cash.Value >= script.Parent.Parent.Parent.Cash.Value then
		plr.leaderstats.Cash.Value -= script.Parent.Parent.Parent.Cash.Value
		script.Parent.Parent.Click:Play()
		tool = game.ReplicatedStorage.Models.Tools[ToolName]:clone()
		tool.Parent = workspace
		if tool:FindFirstChild("Folder") then
			for _, child in ipairs(tool.Folder:GetChildren()) do 
				if child.ClassName == "BasePart" or child.ClassName == "Part" or child.ClassName == "UnionOperation"  or child.ClassName == "MeshPart" or child.ClassName == "WedgePart" or child.ClassName == "CornerWedgePart" or child.ClassName == "SpherePart" or child.ClassName == "CylinderPart" then 
					child.Position = Vector3.new(script.Parent.Parent.Parent.Parent.spav.Position.X, script.Parent.Parent.Parent.Parent.spav.Position.Y , script.Parent.Parent.Parent.Parent.spav.Position.Z)
				end
			end
		end
		game:GetService("TweenService"):Create(tool.Handle, TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut), {CFrame = script.Parent.Parent.Parent.Parent.spav.CFrame}):Play()
	end
end)