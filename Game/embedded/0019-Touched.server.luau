script.Parent.Triggered:Connect(function(plr)
	plr.leaderstats.Cash.Value += 50
	script.Parent.Parent:Destroy()
end)