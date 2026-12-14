script.Parent.RemoteEvent.OnServerEvent:Connect(function(plr, event)
	if event == nil then
		local tool = game.ReplicatedStorage.Models.Tools:FindFirstChild(script.Parent.Name):Clone()
		tool.Parent = workspace
		tool.Handle.Position = script.Parent.Handle.Position
		script.Parent:Destroy()
		plr.Character.ScriptRunZ.kg.Value -= 1
	end
end)
