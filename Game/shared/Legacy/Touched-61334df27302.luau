script.Parent.Triggered:Connect(function(plr)
	plr.leaderstats.Cash.Value += 500
	script.Parent.Parent:Destroy()
end)