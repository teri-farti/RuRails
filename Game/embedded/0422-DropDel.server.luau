script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr)
	local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(script.Parent.Name):Clone()
	tool.Parent = workspace
	tool.Handle.Position = script.Parent.Handle.Position
	script.Parent.Power.Parent = tool
	script.Parent:Destroy()
	plr.Character.ScriptRunZ.kg.Value -= 1
end)
