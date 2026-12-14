game.Players.PlayerAdded:Connect(function(player)
	local gui = game.ReplicatedStorage.GUI.Loading:Clone()
	gui.Parent = player.PlayerGui
	for i = 0,5,1 do
		gui.Frame.TextLabel.Text = "Loading ".."."
		wait(0.35)
		gui.Frame.TextLabel.Text = "Loading "..".."
		wait(0.35)
		gui.Frame.TextLabel.Text = "Loading ".."..."
		wait(0.35)
		gui.Frame.TextLabel.Text = "Loading ".."...."
		wait(0.35)
		gui.Frame.TextLabel.Text = "Loading ".."....."
		wait(0.35)
	end
	gui.Frame:TweenPosition(UDim2.new(0, 0, 1.5, 0), Enum.EasingDirection.InOut, Enum.EasingStyle.Quint, 2)
	wait(4)
	gui:Destroy()
end)