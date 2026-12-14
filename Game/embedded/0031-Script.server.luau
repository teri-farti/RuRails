script.Parent.Triggered:Connect(function(plr)
	game.ReplicatedStorage.Tools["Сanister"]:Clone().Parent = plr.Backpack
	script.Parent:Destroy()
end)